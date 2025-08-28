trigger LeadTrigger on Lead (before insert, before update, after insert, after update) {
    LeadTriggerHandler lth = new LeadTriggerHandler();
    lth.run();
    
    /*
    if (System.Trigger.isInsert) {
        for (Lead leads : Trigger.new) {
        	leads.Rating = 'Cold';
    	}
    } else if (System.Trigger.isUpdate) {
        for (Lead leads : Trigger.new) {
            Lead oldLead = (Lead) Trigger.OldMap.get(leads.Id);
            if (leads.Rating == 'Warm' && oldLead.Rating != leads.Rating) {
                leads.Status = 'Working';
            }
        }
    }
    
    // 1 OBJECT 1 TRIGGER
    //1. Ketika lead masuk, 
    //	a. buatkan satu value concatenate antara industry, lead source, simpan di field
    if (System.Trigger.isInsert && Trigger.isBefore) {
        for (Lead leads : Trigger.new) {
            if (!String.isBlank(leads.Industry) || !String.isBlank(leads.LeadSource)) leads.Industry_Source__c = leads.Industry + ' - ' + leads.LeadSource;
        }
    }
    //	b. ketika field status diupdate ke contact lead, rating jadi warm
    if (System.Trigger.isUpdate && Trigger.isBefore) {
        for (Lead leads : Trigger.new) {
            Lead oldLead = (Lead) Trigger.OldMap.get(leads.Id);
            if (leads.Status == 'Working - Contacted' && oldLead.Status != leads.Status) {
                leads.Rating = 'Warm';
            }
        }
    }
    //	c. ketika lead status diupdate dari working ke close, rating jadi cold
    if (System.Trigger.isUpdate && Trigger.isBefore) {
        for (Lead leads : Trigger.new) {
            Lead oldLead = (Lead) Trigger.OldMap.get(leads.Id);
            if (leads.Status == 'Closed - Not Converted' && oldLead.Status != leads.Status) {
                leads.Rating = 'Cold';
            }
        }
    }
 
    //3. Ketika lead masuk, send email ke bebas
    if (Trigger.isInsert && Trigger.isAfter) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Lead leads : Trigger.new) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject('Tes email dari lead bernama ' + leads.LastName);
            email.setToAddresses(new List<String> {leads.Email});
            email.setPlainTextBody('Ini adalah isi emailnya');
            emails.add(email);
        }
        Messaging.sendEmail(emails);
    }
    
    /* List<Lead> existingIndustry = [
        SELECT Id, Phone
        FROM Phone
        WHERE Industry != null
    ];
    Map<String, Id> leadIndustryToId = new Map<String, Id>();
    for (Lead leads : existingIndustry) leadIndustryToId.put(leads.Industry, leads.Id);
    
    if (Trigger.isInsert && Trigger.isBefore) {
        for (Lead leads : Trigger.new) {
            // Validation Rule ketika industry kosong
            if (String.isBlank(leads.Industry)) leads.addError('Industry harus diisi');
            // Validation 
        }
    } */
    
    
    //=============================================================================================================================================
    /*if (Trigger.isUpdate && Trigger.isAfter) {
        System.Debug('Masuk sini');
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        List<Account> accountToInsert = new List<Account>();
        List<Contact> contactToInsert = new List<Contact>();
        
        for (Lead leads : Trigger.new) {
            Lead oldLead = (Lead) Trigger.OldMap.get(leads.Id);
            
            //Jika ada perubahan status ke closed converted
            if (leads.Status == 'Closed - Converted' && oldLead.Status != leads.Status) {
                
                // Convert jadi account dan contact
                Account newAccount = new Account(
                	Name = leads.LastName + '\'s Account', //required
                    Industry = leads.Industry, //validation rule account
                    Phone = leads.Phone // validation rule account
                );
                insert newAccount;
                Contact newContact = new Contact(
                    Salutation = leads.Salutation,
                    FirstName = leads.FirstName,
                	LastName = leads.LastName, //required
                    AccountId = newAccount.Id,
                    LeadSource = leads.LeadSource
                );
                insert newContact;
                
                // Kirim email
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            	email.setSubject('Lead ' + leads.LastName + ' Berhasil Di Convert!');
            	email.setToAddresses(new List<String> {leads.Email});
            	email.setPlainTextBody('Berhasil mengconvert leads: ' + leads.LastName);
            	emails.add(email);
                
                
            }
        }
        Messaging.sendEmail(emails);
    }
    //===============================================================================================================================================
    if (Trigger.isAfter && Trigger.isUpdate) {
        Set<Id> leadsToConvert = new Set<Id>();

        for (Lead ld : Trigger.new) {
            Lead oldLead = Trigger.oldMap.get(ld.Id);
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
                    Lead convertedLead = Trigger.newMap.get(leadConverts[i].getLeadId());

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
    }*/
}