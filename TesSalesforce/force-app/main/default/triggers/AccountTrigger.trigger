trigger AccountTrigger on Account (before insert, before update, after insert) {
    AccountTriggerHandler ath = new AccountTriggerHandler();
    ath.run();
    
	/*//2. Ketika account masuk, 
    //	a. ketika type prospect, generate oppty relate account
    if (System.Trigger.isInsert && System.Trigger.isAfter) {
        for (Account accounts : Trigger.new) {
            if (accounts.Type == 'Prospect') {
                Opportunity oppty = new Opportunity(
                    AccountId = accounts.Id,
                	Name = accounts.Name + '\'s Opportunity',
                    CloseDate = Date.today().addDays(10),
                    StageName = 'Prospecting'
                );
                insert oppty;
            }
        }
    }
    //	b. ketika account diinsert/update dengan existing account number, parent account akan ke relate dengan account existing
    List<Account> existingAccount = [
        SELECT Id, AccountNumber
        FROM Account
        WHERE AccountNumber != null
    ];
    Map<String, Id> accNumberToID = new Map<String, Id>();
    for (Account accounts : existingAccount) accNumberToID.put(accounts.AccountNumber, accounts.Id);
    
    if ((Trigger.isInsert || Trigger.isUpdate) && Trigger.isBefore) {
        for (Account accounts : Trigger.new) {
            //	b. ketika account diinsert/update dengan existing account number, parent account akan ke relate dengan account existing
            if (accNumberToID.containsKey(accounts.AccountNumber)) {
            	accounts.ParentId = accNumberToID.get(accounts.AccountNumber);
        	}
            //	c. buatkan validasi dari trigger ketika phone kosong, muncul validasi
            if (String.isBlank(accounts.Phone)) accounts.addError('Phone harus diisi');
        }
    }
    
    List<Account> existingIndustry = [
        SELECT Id, Industry
        FROM Account
        WHERE Industry != null
    ];
    Map<String, Id> accIndustryToID = new Map<String, Id>();
    for (Account accounts : existingIndustry) accIndustryToID.put(accounts.Industry, accounts.Id);
    
    for (Account accounts : Trigger.new) {
        if (Trigger.isInsert && Trigger.isBefore) {
        	//Validation ketika industry kosong
        	if (String.isBlank(accounts.Industry)) accounts.addError('Industry tidak boleh kosong!');
        	//Validation ketika industry sama
        	if (accIndustryToID.containsKey(accounts.Industry)) accounts.addError('Industry sudah dimiliki oleh account dengan ID: ' + accIndustryToID.get(accounts.Industry));
    	}
    }
    */
}