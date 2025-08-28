@isTest
public class InvoiceExpirationScheduler_Test {
    @isTest
    static void testScheduler() {
        Invoice__c invoice = new Invoice__c(
            Amount__c = 10000,
            Status__c = 'Pending',
            Payment_Method__c = 'Credit Card',
            Payment_Date__c = Date.today(),
            Expired_Date__c = Date.today().addDays(-1)
        );
        insert invoice;

        Test.startTest();
        new InvoiceExpirationScheduler().execute(null);
        Test.stopTest();

        Invoice__c updatedInv = [SELECT Payment_Method_Detail__c FROM Invoice__c WHERE Id = :invoice.Id];
        System.assertEquals('Expired', updatedInv.Payment_Method_Detail__c);
    }
}
