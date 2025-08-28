@isTest
public class TargetVisitClass_Test {
    @testSetup static void testClassSetup() {
        //Create Account
        Account accountA = new Account(Name = 'Spv A');
        insert accountA;
        Account accountB = new Account(Name = 'Spv B');
        insert accountB;
        Account accountC = new Account(Name = 'Spv C');
        insert accountC;
        
        //Create Target Visit
        Target_Visit__c tv1 = new Target_Visit__c(Name = 'Benyamin', Account__c = accountA.Id, Industry__c = 'Farming');
        insert tv1;
        Target_Visit__c tv2 = new Target_Visit__c(Name = 'Ruben', Account__c = accountB.Id, Industry__c = 'Technology');
        insert tv2;
        Target_Visit__c tv3 = new Target_Visit__c(Name = 'Yehuda', Account__c = accountC.Id, Industry__c = 'Bank');
        insert tv3;
        
        //Create Visit
        Visit__c v1 = new Visit__c(Name = 'B1', Account__c = accountA.Id, Visit_Status__c = 'Completed');
        Visit__c v4 = new Visit__c(Name = 'B2', Account__c = accountA.Id, Visit_Status__c = 'Open');
        //insert new List<Visit__c>{v1, v4};
        Visit__c v2 = new Visit__c(Name = 'R1', Account__c = accountB.Id, Visit_Status__c = 'Completed');
        Visit__c v5 = new Visit__c(Name = 'R2', Account__c = accountB.Id, Visit_Status__c = 'Completed');
        Visit__c v6 = new Visit__c(Name = 'R3', Account__c = accountB.Id, Visit_Status__c = 'Open');
        //insert new List<Visit__c>{v2, v5, v6};
        Visit__c v3 = new Visit__c(Name = 'Y1', Account__c = accountC.Id, Visit_Status__c = 'Open');
        Visit__c v7 = new Visit__c(Name = 'Y2', Account__c = accountC.Id, Visit_Status__c = 'Open');
        Visit__c v8 = new Visit__c(Name = 'Y3', Account__c = accountC.Id, Visit_Status__c = 'Open');
        //insert new List<Visit__c>{v3, v7, v8};
        insert new List<Visit__c>{v1, v2, v3, v4, v5, v6, v7, v8};
        
    }
    
    @isTest static void testIndustryFarming() {
        TergetVisitClass.countActualVisit('Farming');
        Target_Visit__c updatedTargetVisit = [
            SELECT Id, Actual_Visit__c
            FROM Target_Visit__c
            WHERE Name = 'Benyamin'
        ];
        System.assertEquals(1, updatedTargetVisit.Actual_Visit__c, 'Expected completed visit count of each account industry');
    }
    
    @isTest static void testIndustryTechnology() {
        TergetVisitClass.countActualVisit('Technology');
        Target_Visit__c updatedTargetVisit = [
            SELECT Id, Actual_Visit__c
            FROM Target_Visit__c
            WHERE Name = 'Ruben'
        ];
        System.assertEquals(2, updatedTargetVisit.Actual_Visit__c, 'Expected completed visit count of each account industry');
    }
    
    @isTest static void testIndustryBank() {
        TergetVisitClass.countActualVisit('Bank');
        Target_Visit__c updatedTargetVisit = [
            SELECT Id, Actual_Visit__c
            FROM Target_Visit__c
            WHERE Name = 'Yehuda'
        ];
        System.assertEquals(0, updatedTargetVisit.Actual_Visit__c, 'Expected completed visit count of each account industry');
    }
}