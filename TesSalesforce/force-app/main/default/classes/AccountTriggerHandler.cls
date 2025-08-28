public class AccountTriggerHandler extends TriggerHandler {
    protected override void afterInsert() {
        List<Opportunity> opptyToInsert = new List<Opportunity>();
        for (Account accounts : (List<Account>) Trigger.new) {
            if (accounts.Type == 'Prospect') {
                Opportunity oppty = new Opportunity(
                    AccountId = accounts.Id,
                	Name = accounts.Name + '\'s Opportunity',
                    CloseDate = Date.today().addDays(10),
                    StageName = 'Prospecting'
                ); 
                opptyToInsert.add(oppty);
            }
        }
        insert opptyToInsert;
    }
    
    protected override void beforeInsert() {
        methodA();
    }
    
    protected override void beforeUpdate() {
        methodA();
    }
    
    public void methodA() {
        List<Account> existingAccount = [
            SELECT Id, AccountNumber
            FROM Account
            WHERE AccountNumber != null
        ];
        Map<String, Id> accNumberToID = new Map<String, Id>();
        for (Account accounts : existingAccount) accNumberToID.put(accounts.AccountNumber, accounts.Id);
        
        for (Account accounts : (List<Account>) Trigger.new) {
            //	b. ketika account diinsert/update dengan existing account number, parent account akan ke relate dengan account existing
            if (accNumberToID.containsKey(accounts.AccountNumber)) {
            	accounts.ParentId = accNumberToID.get(accounts.AccountNumber);
        	}
            //	c. buatkan validasi dari trigger ketika phone kosong, muncul validasi
            if (String.isBlank(accounts.Phone)) accounts.addError('Phone harus diisi');
        }
    }
}