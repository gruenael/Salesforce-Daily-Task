public class InvoiceExpirationScheduler implements Schedulable {
    public void execute(SchedulableContext sc) {
        List<Invoice__c> candidates = [
            SELECT Id, Status__c, Payment_Date__c, Expired_Date__c, Payment_Method_Detail__c
            FROM Invoice__c
            WHERE Payment_Date__c != null AND Expired_Date__c != null
        ];

        List<Invoice__c> invoicesToUpdate = new List<Invoice__c>();

        for (Invoice__c invoice : candidates) {
            if (invoice.Payment_Date__c > invoice.Expired_Date__c &&
                (invoice.Payment_Method_Detail__c == null || invoice.Payment_Method_Detail__c != 'Expired')) {
                invoice.Status__c = 'Cancel';
                invoice.Payment_Method_Detail__c = 'Expired';
                invoicesToUpdate.add(invoice);
            }
        }

        if (!invoicesToUpdate.isEmpty()) {
            Database.update(invoicesToUpdate, false);
        }
    }
}
