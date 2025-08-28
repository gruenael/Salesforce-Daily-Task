public class TergetVisitClass {
    public static void countActualVisit(String industryFilter) {
        List<Account> accountsWithVisits = [
            SELECT Id,
                (SELECT Id, Industry__c FROM Target_Visits__r WHERE Industry__c = :industryFilter),
                (SELECT Id, Visit_Status__c FROM Visits__r WHERE Visit_Status__c = 'Completed')
            FROM Account
            WHERE Id IN (
                SELECT Account__c FROM Target_Visit__c WHERE Industry__c = :industryFilter
            )
        ];

        Map<Id, Integer> completedVisitCountPerAccount = new Map<Id, Integer>();
        for (Account acc : accountsWithVisits) {
            Integer completedCount = acc.Visits__r.size();
            completedVisitCountPerAccount.put(acc.Id, completedCount);
        }
        System.debug(completedVisitCountPerAccount);

        List<Target_Visit__c> visitsToUpdate = new List<Target_Visit__c>();
        for (Account acc : accountsWithVisits) {
            Integer completedCount = completedVisitCountPerAccount.get(acc.Id);

            for (Target_Visit__c tv : acc.Target_Visits__r) {
                tv.Actual_Visit__c = completedCount;
                visitsToUpdate.add(tv);
            }
        }

        if (!visitsToUpdate.isEmpty()) {
            update visitsToUpdate;
        }
    }
}