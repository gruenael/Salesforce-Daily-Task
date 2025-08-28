public class InvoiceTriggerHandler extends TriggerHandler{

    protected override void afterInsert() {

        // // Ambil info account buat ditaro di customer
        // Set<Id> accountIds = new Set<Id>();
        // for (Invoice__c invoice : (List<Invoice__c>) Trigger.new) {
        //     if (invoice.Account__c != null && String.isBlank(invoice.External_ID__c)) {
        //         accountIds.add(invoice.Account__c);
        //     }
        // }
        // Map<Id, Account> accountMap = new Map<Id, Account>(
        //     [
        //         SELECT Id, Name, Phone
        //         FROM Account
        //         WHERE Id IN :accountIds
        //     ]
        // );

        // // Bikin list buat nampung invoice yg bakal di masukin
        // List<Invoice__c> invoiceToUpdate = new List<Invoice__c>();

        // for (Invoice__c invoice : (List<Invoice__c>) Trigger.new) {
        //     if (String.isBlank(invoice.External_ID__c)) {
        //         Account account = accountMap.get(invoice.Account__c);

        //         Map<String, Object> payload = new Map<String, Object>{
        //             'amount' => Integer.valueOf(invoice.Amount__c),
        //             'currency' => 'IDR',
        //             'status' => invoice.Status__c != null ? invoice.Status__c.toLowerCase() : 'pending',
        //             'payment_method' => invoice.Payment_Method__c.toString(),
        //             'payment_date' => invoice.Payment_Date__c,
        //             'expired_date' => invoice.Expired_Date__c,
        //             'description' => 'Test Description',
        //             'customer' => new Map<String, Object>{
        //                 'customer_name' => account != null && account.Name != null ? account.Name : '',
        //                 'customer_email' => 'michaelfransiswijaya@gmail.com',
        //                 'customer_phone' => account != null && account.Phone != null ? account.Phone : ''
        //             }
        //         };
        //         String body = JSON.serialize(payload);

        //         HttpResponse response = BootcampPaymentGatewayService.createNewPayment(body);
        //         if (response.getStatusCode().toString().startsWith('2')) {
        //             Map<String,Object> responseBody = (Map<String,Object>) JSON.deserializeUntyped(response.getBody());
        //             if (responseBody.containsKey('id')) {
        //                 invoice.External_ID__c = String.valueOf(responseBody.get('id'));
        //                 invoiceToUpdate.add(invoice);
        //                 System.debug('Success');
        //             }
        //         }
        //         else {
        //             System.debug('Failed to add to API');
        //         }
        //     }
        // }
        // if (!invoiceToUpdate.isEmpty()) {
        //     Database.update(invoiceToUpdate, false);
        // }

        Set<Id> invoiceIds = new Set<Id>();

        for (Invoice__c invoice : (List<Invoice__c>) Trigger.new) {
            if (String.isBlank(invoice.External_ID__c)) {
                invoiceIds.add(invoice.Id);
            }
        }

        if (!invoiceIds.isEmpty()) {
            InvoiceCalloutAsync.sendInvoiceToAPI(invoiceIds);
        }
        // Hasil external id 741d
    }

    protected override void afterUpdate() {
        Set<Id> invoiceIdsToUpdate = new Set<Id>();

        for (Invoice__c invoice : (List<Invoice__c>) Trigger.new) {
            Invoice__c oldInvoice = (Invoice__c) Trigger.oldMap.get(invoice.Id);

            if (invoice.External_ID__c != null &&
                (invoice.Amount__c != oldInvoice.Amount__c ||
                invoice.Status__c != oldInvoice.Status__c ||
                invoice.Payment_Date__c != oldInvoice.Payment_Date__c ||
                invoice.Expired_Date__c != oldInvoice.Expired_Date__c)) {
                
                invoiceIdsToUpdate.add(invoice.Id);
            }
        }

        if (!invoiceIdsToUpdate.isEmpty()) {
            InvoiceCalloutAsync.sendUpdatedInvoiceToAPI(invoiceIdsToUpdate);
        }
    }

    protected override void afterDelete() {
        Set<Id> deletedInvoiceIds = new Set<Id>();

        for (Invoice__c invoice : (List<Invoice__c>) Trigger.old) {
            if (invoice.External_ID__c != null) {
                deletedInvoiceIds.add(invoice.Id);
            }
        }

        if (!deletedInvoiceIds.isEmpty()) {
            InvoiceCalloutAsync.sendDeleteInvoiceToAPI(deletedInvoiceIds);
        }
    }
}