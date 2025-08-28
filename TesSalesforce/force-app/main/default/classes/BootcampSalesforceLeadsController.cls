public with sharing class BootcampSalesforceLeadsController {
    @AuraEnabled(cacheable=true) //Khusus query
    public static List<Lead> getLeads() {
        return [
            SELECT Id, FirstName, LastName, Company, Email
            FROM Lead
            ORDER BY CreatedDate DESC
            LIMIT 5
        ];
    }

    @AuraEnabled
    public static string saveLeads(Object data) {
        String message = '';
        try {

            Map<String, Object> dataLead = (Map<String,Object>) JSON.deserializeUntyped(JSON.serializePretty(data));
            Lead newLead = new Lead();
            newLead.FirstName = (String) dataLead.get('firstName');
            newLead.LastName = (String) dataLead.get('lastName');
            newLead.Company = (String) dataLead.get('company');
            newLead.Email = (String) dataLead.get('email');

            Database.insert(newLead, true);

            message = 'success';
        } catch (Exception e) {
            message = 'error';
            throw new AuraHandledException(e.getMessage());
        }
        return message;
    }

    @AuraEnabled
    public static String updateLeads(Map<String, Object> data) {
        try {
            Id leadId = (Id) data.get('Id');
            Lead leadToUpdate = [
                SELECT Id, FirstName, LastName, Email, Company 
                FROM Lead 
                WHERE Id = :leadId
            ];

            leadToUpdate.FirstName = (String)data.get('firstName');
            leadToUpdate.LastName = (String)data.get('lastName');
            leadToUpdate.Email = (String)data.get('email');
            leadToUpdate.Company = (String)data.get('company');

            Database.update(leadToUpdate, true);

            return 'success';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

}