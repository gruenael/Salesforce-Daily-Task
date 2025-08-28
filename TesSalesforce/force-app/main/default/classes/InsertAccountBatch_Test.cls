@isTest
private class InsertAccountBatch_Test {
    @isTest
    static void testBatch() {
        // Create an Account so that start() returns something
        insert new Account(Name = 'Trigger Account', Phone = '1123124');

        Test.startTest();
        Database.executeBatch(new InsertAccountBatch(), 1);
        Test.stopTest();

        Integer count = [SELECT COUNT() FROM Account WHERE Name LIKE 'Batch Account%'];
        System.assertEquals(50, count);
    }
}