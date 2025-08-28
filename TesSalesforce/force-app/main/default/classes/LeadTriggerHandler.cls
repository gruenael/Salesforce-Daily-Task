public class LeadTriggerHandler extends TriggerHandler{
    //Tes komen
    // Komen dari devcon
    protected override void beforeInsert() {
        // 1a
        for (Lead leads : (List<Lead>) Trigger.new) {
            if (!String.isBlank(leads.Industry) || !String.isBlank(leads.LeadSource)) leads.Industry_Source__c = leads.Industry + ' - ' + leads.LeadSource;
        }
    }
    
    protected override void beforeUpdate() {
        // 1b
        for (Lead leads : (List<Lead>) Trigger.new) {
            Lead oldLead = (Lead) Trigger.OldMap.get(leads.Id);
            if (leads.Status == 'Working - Contacted' && oldLead.Status != leads.Status) {
                leads.Rating = 'Warm';
            }
        }
        // 1c
        for (Lead leads : (List<Lead>) Trigger.new) {
            Lead oldLead = (Lead) Trigger.OldMap.get(leads.Id);
            if (leads.Status == 'Closed - Not Converted' && oldLead.Status != leads.Status) {
                leads.Rating = 'Cold';
            }
        }
    }
    
    protected override void afterInsert() {
        // 3
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Lead leads : (List<Lead>) Trigger.new) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject('Tes email dari lead bernama ' + leads.LastName);
            email.setToAddresses(new List<String> {leads.Email});
            email.setPlainTextBody('Ini adalah isi emailnya');
            emails.add(email);
        }
        Messaging.sendEmail(emails);
    }
    
    protected override void afterUpdate() {
        // convert lead
        Set<Id> leadsToConvert = new Set<Id>();

        for (Lead ld : (List<Lead>) Trigger.new) {
            Lead oldLead = (Lead) Trigger.oldMap.get(ld.Id);
            if (oldLead.Status != ld.Status && ld.Status.contains('Closed - Converted')) {
                leadsToConvert.add(ld.Id);
            }
        }

        if (!leadsToConvert.isEmpty()) {
            LeadStatus convertStatus = [
                SELECT Id, ApiName 
                FROM LeadStatus 
                WHERE IsConverted = true 
                LIMIT 1
            ];

            List<Database.LeadConvert> leadConverts = new List<Database.LeadConvert>();

            for (Id leadId : leadsToConvert) {
                Database.LeadConvert lc = new Database.LeadConvert();
                lc.setLeadId(leadId);
                lc.setConvertedStatus(convertStatus.ApiName);
                leadConverts.add(lc);
            }

            List<Database.LeadConvertResult> results = Database.convertLead(leadConverts, false);

            for (Integer i = 0; i < results.size(); i++) {
                Database.LeadConvertResult res = results[i];
                if (res.isSuccess()) {
                    Lead convertedLead = (Lead) Trigger.newMap.get(leadConverts[i].getLeadId());

                    if (convertedLead.Email != null) {
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setToAddresses(new String[] { convertedLead.Email });
                        email.setSubject('Thank you for your interest!');
                        email.setPlainTextBody('Hi ' + convertedLead.FirstName + ',\n\nThank you for your interest. We have successfully converted your details into our system. Our team will be in touch with you shortly.\n\nBest regards,\nYour Company Name');
                        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
                    }
                } else {
                    System.debug('Lead conversion failed: ' + res);
                    // Optional: Add error handling/logging
                }
            }
        }
    }
}