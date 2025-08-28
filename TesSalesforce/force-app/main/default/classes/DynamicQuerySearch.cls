public class DynamicQuerySearch {
	@InvocableMethod(label='Dynamic Search' description='Query based on field type and value inputted')
	public static List<List<Account>> myInvocableMethod(List<InputValue> inputStrings) {
		// Your logic here
        List<List<Account>> listAccount = new List<List<Account>>();
        InputValue input = inputStrings[0];
        String query = 'SELECT Id, Name, Industry, AccountSource FROM Account WHERE ' + input.fieldType + ' LIKE \'%' + input.valueInput + '%\'';
        List<Account> results = Database.query(query);
    
        listAccount.add(results);
    
        return listAccount;
	}

    public class InputValue {
        @InvocableVariable
        public String fieldType;

        @InvocableVariable
        public String valueInput;
    }
}