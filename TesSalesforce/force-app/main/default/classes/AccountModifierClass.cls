public class AccountModifierClass {
    public static void inputAccount(String accName, String accSource, String industry, String externalId) {
        Account newAccount = new Account();
        newAccount.Name = accName;
        newAccount.AccountSource = accSource;
        newAccount.Industry = industry;
        newAccount.External_ID__c = externalId;
        insert newAccount;
    }
    
    public static void updateAccount(String accName, String accSource, String industry, String externalId) {
        Account queriedAcc = [
        	SELECT Id
          	FROM Account
          	WHERE External_Id__c =: externalId LIMIT 1
        ];
        queriedAcc.Name = accName;
        queriedAcc.AccountSource = accSource;
        queriedAcc.Industry = industry;
        update queriedAcc;
    }
    
    public static void inputAccountAndContact(String accName, String accSource, String industry, String contactName, String phone, String mail) {
        Account newAccount = new Account();
        Contact newContact = new Contact();
        
        newAccount.Name = accName;
        newAccount.AccountSource = accSource;
        newAccount.Industry = industry;
        
        insert newAccount;
        
        newContact.LastName = contactName;
        newContact.Phone = phone;
        newContact.Email = mail;
        newContact.AccountId = newAccount.Id;
        
        insert newContact;
    }
    
    public static void countContact(String accountId) {
        Integer contactCount = [
            SELECT COUNT()
            FROM Contact
            WHERE AccountId	=: accountId
        ];
        
        Account account = [
            SELECT Id
            FROM Account
            WHERE Id = :accountId
        ];
        account.Contact_Count__c = contactCount;
        update account;
    }
    
    public static void inputAccountMapping(String industry) {
        Account_Mapping__c accMapping = new Account_Mapping__c();
        accMapping.Industry__c = industry;
        
        insert accMapping;
    }
    
    public static void mapAccountLookupByIndustry() {
        List<Account_Mapping__c> accountMappings = [
            SELECT Id, Industry__c 
            FROM Account_Mapping__c 
            WHERE Account__c = null
        ];

        List<Account> accounts = [
            SELECT Id, Industry 
            FROM Account 
            WHERE Name IN ('Spv A', 'Spv B', 'Spv C', 'SPV None')
        ];

        for (Account_Mapping__c accMapping : accountMappings) {
            Boolean foundSame = false;
            for (Account acc : accounts) {
                if (acc.Industry == accMapping.Industry__c) {
                    accMapping.Account__c = acc.Id;
                    foundSame = true;
                    break;
                }
            }

            if (!foundSame) {
                for (Account acc : accounts) {
                    if (acc.Name == 'SPV None') {
                        accMapping.Account__c = acc.Id;
                        break;
                    }
                }
            }
        }

        update accountMappings;
    }
    
    public static void getAccountBySource(String source) {
        List<Account> accounts = [
            SELECT Name, AccountSource, Industry
            FROM Account
            WHERE AccountSource =: source
        ];
        
        for (Account acc : accounts) {
            System.debug('Name: ' + acc.Name + ' Source: ' + acc.AccountSource + ' Industry: ' + acc.Industry);
        }
    }
    
    public static void getContactByAccountSource(String source) {
        List<Contact> contacts = [
            SELECT Name, Phone, Email
            FROM Contact
            WHERE Account.AccountSource =: source
        ];
        
        for (Contact cont : contacts) {
            System.debug('Name: ' + cont.Name + ' Phone: ' + cont.Phone + ' Email: ' + cont.Email);
        }
    }
}