@isTest
public class AccountModifierClass_Test {
    @testSetup static void testClassSetup() {
        // Account: name, source, industry, externalid, contact count
        Account acc1 = new Account(Name = 'Spv A', AccountSource = 'Web', Industry = 'Agriculture');
        Account acc2 = new Account(Name = 'Spv B', AccountSource = 'Email', Industry = 'Apparel');
        Account acc3 = new Account(Name = 'Spv C', AccountSource = 'Phone Inquiry', Industry = 'Banking');
        Account acc4 = new Account(Name = 'SPV None', AccountSource = 'Referral', Industry = 'Other');
        insert new List<Account>{acc1, acc2, acc3, acc4};
        
        // Contact: last name, phone, email, account__c
        Contact contact1 = new Contact(LastName = 'Contact A', Phone = '08123456789', Email = 'a@test.com', AccountId = acc1.Id);
        Contact contact2 = new Contact(LastName = 'Contact B', Phone = '08234567890', Email = 'b@test.com', AccountId = acc1.Id);
        insert new List<Contact>{contact1, contact2};
        
        // Account mapping: industry, account__c
        Account_Mapping__c mapping1 = new Account_Mapping__c(Industry__c = 'Agriculture');
        Account_Mapping__c mapping2 = new Account_Mapping__c(Industry__c = 'Apparel');
        insert new List<Account_Mapping__c>{mapping1, mapping2};
    }
    
    @isTest static void testInputAccount() {
        AccountModifierClass.inputAccount('New Acc', 'Web', 'Education', 'EXT123');

        Account inserted = [SELECT Name, External_ID__c FROM Account WHERE External_ID__c = 'EXT123' LIMIT 1];
        System.assertEquals('New Acc', inserted.Name);
    }

    @isTest static void testUpdateAccount() {
        Account acc = new Account(Name = 'ToUpdate', External_ID__c = 'UPD001');
        insert acc;

        AccountModifierClass.updateAccount('Updated Name', 'Phone Inquiry', 'Retail', 'UPD001');

        Account updated = [SELECT Name, AccountSource FROM Account WHERE External_ID__c = 'UPD001'];
        System.assertEquals('Updated Name', updated.Name);
        System.assertEquals('Phone Inquiry', updated.AccountSource);
    }

    @isTest static void testInputAccountAndContact() {
        AccountModifierClass.inputAccountAndContact('New Acc 2', 'Partner', 'Finance', 'John Doe', '0811223344', 'john@example.com');

        Contact insertedContact = [SELECT LastName, Email FROM Contact WHERE Email = 'john@example.com' LIMIT 1];
        System.assertEquals('John Doe', insertedContact.LastName);
    }

    @isTest static void testCountContact() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Spv A' LIMIT 1];

        AccountModifierClass.countContact(acc.Id);

        Account updated = [SELECT Contact_Count__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(2, updated.Contact_Count__c);
    }

    @isTest static void testInputAccountMapping() {
        AccountModifierClass.inputAccountMapping('Agriculture');

        Account_Mapping__c mapping = [SELECT Industry__c FROM Account_Mapping__c WHERE Industry__c = 'Agriculture' LIMIT 1];
        System.assertEquals('Agriculture', mapping.Industry__c);
    }

    @isTest static void testMapAccountLookupByIndustry() {
        AccountModifierClass.mapAccountLookupByIndustry();

        List<Account_Mapping__c> mappings = [
            SELECT Account__r.Name, Industry__c
            FROM Account_Mapping__c
        ];

        for (Account_Mapping__c mapping : mappings) {
            if (mapping.Industry__c == 'Agriculture') {
                System.assertEquals('Spv A', mapping.Account__r.Name);
            } else if (mapping.Industry__c == '') {
                System.assertEquals('SPV None', mapping.Account__r.Name);
            }
        }
    }

    @isTest static void testGetAccountBySource() {
        AccountModifierClass.getAccountBySource('Web');
        // No asserts needed since this only prints debug info
    }

    @isTest static void testGetContactByAccountSource() {
        AccountModifierClass.getContactByAccountSource('Web');
        // No asserts needed since this only prints debug info
    }
}