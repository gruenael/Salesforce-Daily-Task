public with sharing class BootcampPaymentGatewayController {
    // Isinya method buat panggil servicesnya, lempar parameter ke service
    // Insert invoice ketika status api success
    // expired date 1 hari setelah
    // Id preview json abis input yang jadi external id di salesforce

    @AuraEnabled
    public static void createInvoice(Map<String, Object> invoiceData) {
        Invoice__c invoice = new Invoice__c();

        invoice.Amount__c = (Decimal) invoiceData.get('Amount__c');
        // invoice.Currency__c = (String) invoiceData.get('Currency__c');
        invoice.Status__c = (String) invoiceData.get('Status__c');
        invoice.Payment_Method__c = (String) invoiceData.get('Payment_Method__c');
        invoice.Payment_Method_Detail__c = (String) invoiceData.get('Payment_Method_Detail__c');
        // invoice.Payment_Date__c = (Date) invoiceData.get('Payment_Date__c');
        // invoice.Expired_Date__c = (Date) invoiceData.get('Expired_Date__c');
        // invoice.Account__c = (Id) invoiceData.get('Account__c');

        insert invoice;
    }

    @AuraEnabled
    public static Id createAccount(String name, String email, String phone) {
        Account acc = new Account();
        acc.Name = name;
        acc.Phone = phone;

        insert acc;
        return acc.Id;
    }


    
    public static String testCreatePayment() {
        HttpResponse response = BootcampPaymentGatewayService.createNewPayment(generatePayment());

        // Kalo status codenya depannya 2 berarti sukses
        if (response.getStatusCode().toString().startsWith('2')) {
            Map<String, Object> resBody = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            System.debug(resBody);
            String extId = String.valueOf(resBody.get('id'));

            insertInvoice(extId);   

            System.debug('invoice successfully created');
            return 'invoice successfully created';
        }
        else {
            return 'Http Error';
        }
    }

    public static String updatePayment() {
        Invoice__c invoiceToUpdate = [
            SELECT Id, External_ID__c, Status__c, Payment_Date__c
            FROM Invoice__c
            WHERE External_ID__c != null LIMIT 1
        ];

        try {
            HttpResponse response = BootcampPaymentGatewayService.updatePayment(generateUpdatePayment(), invoiceToUpdate.External_ID__c);

            if (response.getStatusCode().toString().startsWith('2')) {
                invoiceToUpdate.Status__c = 'Paid';
                invoiceToUpdate.Payment_Date__c = Datetime.now();
                Database.update(invoiceToUpdate, false);

                System.debug('Successfully updated');
            }
            return 'success';
        } catch (Exception e) {
            System.debug('Error');
            return 'error';
        }
    }

    public static void insertInvoice(String extId) {
        Invoice__c invoice = new Invoice__c();
        invoice.Amount__c = 450000;
        invoice.Status__c = 'Pending';
        invoice.Payment_Method__c = 'Credit Card';
        invoice.Payment_Date__c = Datetime.now();
        invoice.Expired_Date__c = Datetime.now().addDays(1);
        invoice.External_ID__c = extId;
        invoice.Account__c = '001gK00000C1vyKQAR';
        Database.insert(invoice, false);
    }

    public static String generatePayment(){
        JSONGenerator generator = JSON.createGenerator(true);
        generator.writeStartObject();
        generator.writeNumberField('amount', 450000);
        generator.writeStringField('currency', 'IDR');
        generator.writeStringField('status', 'pending');
        generator.writeStringField('payment_method', 'credit card');
        generator.writeStringField('description', 'Payment for Bootcamp');
        generator.writeFieldName('customer');
        generator.writeStartObject();
        generator.writeStringField('customer_name', 'Johnny Storm');
        generator.writeStringField('customer_email', 'jstorm@futurefoundation.com');
        generator.writeStringField('customer_phone', '08123456789');
        generator.writeEndObject();
        generator.writeEndObject();

        return generator.getAsString();
    }

    public static String generateUpdatePayment() {
        JSONGenerator generator = json.createGenerator(true);
        generator.writeStartObject();
        generator.writeStringField('status', 'success');
        generator.writeStringField('paid_date', String.valueOf(System.now()));
        generator.writeStringField('trnnsaction_id', 'TRANS-SCS-11412');
        generator.writeEndObject();

        return generator.getAsString();
    }

    @AuraEnabled
    public static String fetchInvoices() {
        HttpResponse response = BootcampPaymentGatewayService.getPayments();

        if (response.getStatusCode().toString().startsWith('2')) {
            return response.getBody();
        } else {
            throw new AuraHandledException('error fetching data: ' + response.getBody());
        }
    }

    @AuraEnabled
    public static List<Invoice__c> getInvoicesByPaymentMethod(String paymentMethod) {
        String query = 'SELECT Id, Name, Amount__c, Status__c, Payment_Method__c, Account__r.Name FROM Invoice__c';
        
        if (String.isNotBlank(paymentMethod)) {
            query += ' WHERE Payment_Method__c = :paymentMethod';
        }

        return Database.query(query);
    }

    // LWC
    @AuraEnabled
    public static List<Invoice__c> getInvoices(){
        try {
            return [
                SELECT Id, Amount__c, Account__c, Account__r.Name, Account__r.Phone, External_ID__c, Status__c, Payment_Method__c, Expired_Date__c, Payment_Date__c
                FROM Invoice__c
                WHERE Account__c != NULL
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountsForDropdown() {
        return [
            SELECT Id, Name
            FROM Account
            ORDER BY Name
            LIMIT 100
        ];
    }

    @AuraEnabled
    public static Id createInvoiceWithAccount(
        Decimal amount,
        String status,
        String paymentMethod,
        String description,
        Datetime paymentDate,
        Datetime expiredDate,
        Id accountId
    ) {
        Invoice__c inv = new Invoice__c(
            Amount__c = amount,
            Status__c = status,
            Payment_Method__c = paymentMethod,
            Payment_Method_Detail__c = description,
            Payment_Date__c = paymentDate,
            Expired_Date__c = expiredDate,
            Account__c = accountId
        );
        insert inv;
        return inv.Id;
    }
}