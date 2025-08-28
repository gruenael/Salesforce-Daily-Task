({
    // Call query, call apex disini
    //parameter komponen karena kita mau atur komponent
    // fetchLeads : function(component) {
    //     var actionFetchLead = component.get('c.getLeads');
    //     actionFetchLead.setCallback(this, function(response) {
    //         // check state
    //         let state = response.getState();
    //         if (state == 'SUCCESS') {
    //             // logic running
    //             let leads = response.getReturnValue();
    //             console.log('leads: ', JSON.stringify(leads));
                
    //             if (leads.length > 0) {
    //                 component.set('v.leads', leads);
    //             }
    //         } else if (state == 'ERROR') {
    //             let errors = response.getError();
    //             if (errors) {
    //                 let errorMessage = errors[0].message;
    //             }
    //         }
    //     });
    //     // mentrigger methodnya
    //     $A.enqueueAction(actionFetchLead);
    // },
    fetchLeads : function(component) {
        component.set("v.isLoading", true);

        // Reset pagination
        component.set("v.totalLoaded", 0);
        component.set("v.allLoaded", false);

        var action = component.get('c.getLeads');
        action.setParams({
            offsetSize: 0,
            limitSize: component.get("v.batchSize")
        });

        action.setCallback(this, function(response) {
            if (response.getState() === 'SUCCESS') {
                component.set('v.leads', response.getReturnValue());
                component.set('v.totalLoaded', response.getReturnValue().length);

                if (response.getReturnValue().length < component.get("v.batchSize")) {
                    component.set("v.allLoaded", true);
                }
            } else {
                let errors = response.getError();
                if (errors && errors[0]) {
                    console.error(errors[0].message);
                }
            }

            component.set("v.isLoading", false); // ✅ hide spinner
        });

        $A.enqueueAction(action);
    },


    // saveRecord : function (component) {
    //     console.log('saveRecord called');
        
    //     var actionSave = component.get('c.saveLead');

    //     var jsonData = {
    //         'firstName': component.get('v.firstName'),
    //         'lastName': component.get('v.lastName'),
    //         'company': component.get('v.company'),
    //         'email': component.get('v.email')
    //     }

    //     actionSave.setParams({
    //         'data': jsonData
    //     });

        
    //     actionSave.setCallback(this, function(response) {
    //         // check state
    //         if (response.getState() == 'SUCCESS') {
    //             // logic running
    //             let message = response.getReturnValue();
    //             console.log('message: ', message);

    //             // Optional: close modal, refresh lead list
    //             component.set('v.showFormNew', false);
    //             component.set('v.firstName', '');
    //             component.set('v.lastName', '');
    //             component.set('v.company', '');
    //             component.set('v.email', '');

    //             // Refresh lead list
    //             this.fetchLeads(component);

    //         } else {
    //             let errors = response.getError();
    //             if (errors) {
    //                 let errorMessage = errors[0].message;
    //             }
    //         }
    //     });
    //     $A.enqueueAction(actionSave);
    // }
    saveRecord : function (component) {
        console.log('saveRecord called');

        // let email = component.get("v.email");
        // let lastName = component.get("v.lastName");

        // let emailError = "";
        // let lastNameError = "";
        // let isValid = true;

        // // Validate email
        // if (!email || !/^\S+@\S+\.\S+$/.test(email)) {
        //     emailError = "Please enter a valid email address.";
        //     isValid = false;
        // }

        // // Validate last name
        // if (!lastName || lastName.trim() === "") {
        //     lastNameError = "Last name is required.";
        //     isValid = false;
        // }

        // // Set error messages
        // component.set("v.emailError", emailError);
        // component.set("v.lastNameError", lastNameError);

        // if (!isValid) return;

        // // Clear errors before submitting
        // component.set("v.emailError", null);
        // component.set("v.lastNameError", null);

        let valid = true;

        const lastName = component.get("v.lastName");
        const email = component.get("v.email");

        // Reset errors
        component.set("v.lastNameError", null);
        component.set("v.emailError", null);

        if (!lastName || lastName.trim() === "") {
            // component.set("v.lastNameError", "Last name is required.");
            valid = false;
        }

        if (!email || email.trim() === "") {
            // component.set("v.emailError", "Email is required.");
            valid = false;
        } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
            // component.set("v.emailError", "Enter a valid email address.");
            valid = false;
        }

        if (!valid) {
            return;
        }

        // Update edit more
        const isEditMode = component.get('v.editMode');

        // Insert record
        var action = isEditMode ? component.get('c.updateLeads') : component.get('c.saveLeads');

        var jsonData = {
            'Id' : component.get('v.recordId'),
            'firstName': component.get('v.firstName'),
            'lastName': component.get('v.lastName'),
            'company': component.get('v.company'),
            'email': component.get('v.email')
        };

        action.setParams({
            'data': jsonData
        });

        action.setCallback(this, function(response) {
            if (response.getState() === 'SUCCESS') {
                let message = response.getReturnValue();
                console.log('message lead: ', message);

                if (message === 'success') {
                    // ✅ Close modal
                    component.set('v.showFormNew', false);

                    // ✅ Reset form fields
                    component.set('v.firstName', '');
                    component.set('v.lastName', '');
                    component.set('v.company', '');
                    component.set('v.email', '');

                    component.set('v.recordId', '');
                    component.set('v.editMode', false);
                    
                    component.set("v.isLoading", true);

                    // setTimeout(() => {
                    this.fetchLeads(component);
                    // }, 300);
                }
            } else {
                let errors = response.getError();
                if (errors && errors[0]) {
                    console.error('Error saving lead: ', errors[0].message);
                }
            }
        });

        $A.enqueueAction(action);
    }

})