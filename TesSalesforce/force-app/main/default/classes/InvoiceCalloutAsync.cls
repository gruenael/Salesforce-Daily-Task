public class InvoiceCalloutAsync {
    //1a
    @future(callout=true)
    public static void sendInvoiceToAPI(Set<Id> invoiceIds) {
        List<Invoice__c> invoices = [
            SELECT Id, Amount__c, Status__c, Payment_Method__c, Payment_Date__c, Expired_Date__c, Account__c,
                   Account__r.Name, Account__r.Phone
            FROM Invoice__c
            WHERE Id IN :invoiceIds
        ];

        List<Invoice__c> invoiceToUpdate = new List<Invoice__c>();

        for (Invoice__c invoice : invoices) {
            Map<String, Object> payload = new Map<String, Object>{
                // 'amount' => Integer.valueOf(invoice.Amount__c),
                // 'currency' => 'IDR',
                // 'status' => invoice.Status__c != null ? invoice.Status__c.toLowerCase() : 'pending',
                // 'payment_method' => invoice.Payment_Method__c != null ? invoice.Payment_Method__c : 'credit_card',
                // 'payment_date' => invoice.Payment_Date__c,
                // 'expired_date' => invoice.Expired_Date__c,
                // 'description' => 'Test Description',
                // 'customer' => new Map<String, Object>{
                //     'customer_name' => invoice.Account__r.Name,
                //     'customer_email' => 'initesmichael@singdidiw.com',
                //     'customer_phone' => invoice.Account__r.Phone
                // }
                'payment_method' => invoice.Payment_Method__c != null ? invoice.Payment_Method__c : 'credit_card',
                'payment_details' => invoice.Payment_Method_Detail__c,
                'transaction_detail' => new Map<String, Object>{
                    'salesforce_id' => invoice.Name,
                    'amount' => Integer.valueOf(invoice.Amount__c)
                },
                'customer' => new Map<String, Object>{
                    'fullName' => invoice.Account__r.Name,
                    'email' => 'initesmichael@singdidiw.com',
                    'phone' => invoice.Account__r.Phone
                }
            };

            String body = JSON.serialize(payload);
            HttpResponse response = BootcampPaymentGatewayService.createNewPayment(body);

            if (response.getStatusCode().toString().startsWith('2')) {
                Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                if (responseBody.containsKey('id')) {
                    invoice.External_ID__c = String.valueOf(responseBody.get('id'));
                    invoiceToUpdate.add(invoice);
                }
            }
        }

        if (!invoiceToUpdate.isEmpty()) {
            update invoiceToUpdate;
        }
    }

    //1b
    @future(callout=true)
    public static void sendUpdatedInvoiceToAPI(Set<Id> invoiceIds) {
        List<Invoice__c> invoices = [
            SELECT Id, External_ID__c, Amount__c, Status__c, Payment_Method__c, Payment_Date__c, Expired_Date__c,
                   Account__r.Name, Account__r.Phone
            FROM Invoice__c
            WHERE Id IN :invoiceIds AND External_ID__c != null
        ];

        for (Invoice__c invoice : invoices) {
            Map<String, Object> payload = new Map<String, Object>{
                // 'amount' => Integer.valueOf(invoice.Amount__c),
                // 'currency' => 'IDR',
                // 'status' => invoice.Status__c != null ? invoice.Status__c.toLowerCase() : 'pending',
                // 'payment_method' => invoice.Payment_Method__c != null ? invoice.Payment_Method__c : 'credit_card',
                // 'payment_date' => invoice.Payment_Date__c,
                // 'expired_date' => invoice.Expired_Date__c,
                // 'description' => invoice.Payment_Method_Detail__c,
                // 'customer' => new Map<String, Object>{
                //     'customer_name' => invoice.Account__r.Name,
                //     'customer_email' => 'initesmichael@singdidiw.com',
                //     'customer_phone' => invoice.Account__r.Phone
                // }
                'payment_method' => invoice.Payment_Method__c != null ? invoice.Payment_Method__c : 'credit_card',
                'payment_details' => invoice.Payment_Method_Detail__c,
                'transaction_detail' => new Map<String, Object>{
                    'salesforce_id' => invoice.Name,
                    'amount' => Integer.valueOf(invoice.Amount__c)
                },
                'customer' => new Map<String, Object>{
                    'fullName' => invoice.Account__r.Name,
                    'email' => 'initesmichael@singdidiw.com',
                    'phone' => invoice.Account__r.Phone
                }
            };

            String body = JSON.serialize(payload);

            // Use PATCH method
            HttpResponse response = BootcampPaymentGatewayService.updatePayment(body, invoice.External_ID__c);

            if (!response.getStatusCode().toString().startsWith('2')) {
                System.debug('Update failed for Invoice: ' + invoice.Id);
            }
        }
    }

    //1c
    @future(callout=true)
    public static void sendDeleteInvoiceToAPI(Set<Id> invoiceIds) {
        List<Invoice__c> invoices = [
            SELECT Id, External_ID__c
            FROM Invoice__c
            WHERE Id IN :invoiceIds AND External_ID__c != null
        ];

        for (Invoice__c invoice : invoices) {
            try {
                HttpResponse response = BootcampPaymentGatewayService.deletePayment(invoice.External_ID__c);

                if (!response.getStatusCode().toString().startsWith('2')) {
                    System.debug('Failed to delete external payment for Invoice: ' + invoice.Id);
                }
            } catch (Exception e) {
                System.debug('Exception during external delete for Invoice: ' + invoice.Id + ', ' + e.getMessage());
            }
        }
    }

}
