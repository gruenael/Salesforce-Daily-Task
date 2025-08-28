({
    getPaymentData : function(component) {
        var action = component.get("c.fetchInvoices");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log("state get payment data: " + state);

            if (state === "SUCCESS") {
                var jsonBody = response.getReturnValue();
                var parsed = JSON.parse(jsonBody);

                console.log("Invoice records:", parsed.data);
                component.set("v.invoices", parsed.data);
            } else {
                console.error('Failed to fetch data');
            }
            component.set("v.isLoading", false);
        });
        $A.enqueueAction(action);
    },

    createInvoiceRecord: function(component) {
        var action = component.get("c.createInvoice"); // Apex method to insert Invoice__c        

        // Get field values from component if needed
        var invoiceData = {
            Amount__c: parseInt(component.get("v.amount")),
            // Currency__c:  component.get("v.currency"),
            Status__c: component.get("v.status"),
            Payment_Method__c: component.get("v.paymentMethod"),
            Payment_Method_Detail__c: component.get("v.description"),
            Account__c: component.get("v.selectedAccountId")
            // Expired_Date__c: component.get("v.dueDate"),
            // Customer_Name__c : component.get("v.customerName"),
            // Customer_Email__c : component.get("v.customerEmail"),
            // Customer_Phone__c : component.get("v.customerPhone")
        };

        action.setParams({ invoiceData: invoiceData });

        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log("state create invoice: " + state);
            
            if (state === "SUCCESS") {
                console.log("Invoice created.");
                $A.get("e.force:showToast").setParams({
                    title: "Success",
                    message: "Invoice created and sent to API",
                    type: "success"
                }).fire();

                // Reset form fields
                component.set("v.amount", null);
                component.set("v.currency", null);
                component.set("v.status", null);
                component.set("v.paymentMethod", null);
                component.set("v.description", null);
                component.set("v.selectedAccountId", null);
                component.set("v.dueDate", null);
                component.set("v.customerName", null);
                // component.set("v.customerEmail", null);
                component.set("v.customerPhone", null);

                component.set("v.showFormNew", false);
                this.getPaymentData(component);
            } else {
                console.error(response.getError());
            }
        });

        $A.enqueueAction(action);
    },

    createAccountAndInvoice: function(component) {
        var name = component.get("v.customerName");
        // var email = component.get("v.customerEmail");
        var phone = component.get("v.customerPhone");

        var action = component.get("c.createAccount");
        action.setParams({
            name: name,
            // email: email,
            phone: phone
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var accountId = response.getReturnValue();
                console.log("Account created with ID: " + accountId);

                // Set the returned accountId into component
                component.set("v.selectedAccountId", accountId);

                // Proceed to create Invoice
                this.createInvoiceRecord(component);
            } else {
                console.error(response.getError());
            }
        });

        $A.enqueueAction(action);
    },

    getByPaymentMethod: function(component, paymentMethod) {
        var action = component.get("c.getInvoicesByPaymentMethod");
        action.setParams({ paymentMethod: paymentMethod });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var invoices = response.getReturnValue();
                component.set("v.invoiceList", invoices);
            } else {
                console.error(response.getError());
            }
        });

        $A.enqueueAction(action);
    }

})