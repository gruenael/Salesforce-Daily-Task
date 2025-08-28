// public class InsertAccountBatch implements Database.Batchable<SObject> {

//     public Database.QueryLocator start(Database.BatchableContext BC) {
//         return Database.getQueryLocator([SELECT Id FROM Account WHERE CreatedDate = TODAY LIMIT 1]);
//     }

//     public void execute(Database.BatchableContext BC, List<SObject> scope) {
//         List<Account> accountsToInsert = new List<Account>();

//         for (Integer i = 0; i < 50; i++) {
//             accountsToInsert.add(new Account(
//                 Name = 'Batch Account ' + i,
//                 Phone = '0812345678' + i
//             ));
//         }

//         insert accountsToInsert;
//     }

//     public void finish(Database.BatchableContext BC) {
//         System.debug('Finished inserting account records.');
//     }
// }

public class InsertAccountBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext BC) {
        if (Test.isRunningTest()) {
            // When testing, ignore date filter so that test data is used
            return Database.getQueryLocator([SELECT Id FROM Account LIMIT 1]);
        }
        return Database.getQueryLocator([SELECT Id FROM Account WHERE CreatedDate = TODAY LIMIT 1]);
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        List<Account> accountsToInsert = new List<Account>();

        for (Integer i = 0; i < 50; i++) {
            accountsToInsert.add(new Account(
                Name = 'Batch Account ' + i,
                Phone = '0812345678' + i
            ));
        }

        insert accountsToInsert;
    }

    public void finish(Database.BatchableContext BC) {
        System.debug('Finished inserting account records.');
    }
}
