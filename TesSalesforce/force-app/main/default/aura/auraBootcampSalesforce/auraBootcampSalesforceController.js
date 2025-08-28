({
    // Nyimpan logic event kaya onclick, onchange, dll

    // Method call from initial page / first running method
    doInit : function(component, event, helper) {
        var tableHeaders = [
            {
                columnId: '1',
                columnLabel: 'First Name'
            },
            {
                columnId : '2',
                columnLabel : 'Last Name'
            },
            {
                columnId: '3',
                columnLabel: 'Email'
            }
        ];

        component.set('v.tableHeaders', tableHeaders);
        console.log('tableHeaders: ', JSON.stringify(component.get('v.tableHeaders', tableHeaders)));

        helper.fetchLeads(component);
        
    },

    handleClick : function(component, event, helper) {
        console.log('run');
        
        var buttonName = event.getSource().get('v.name');
        console.log('buttonName: ', buttonName);

        // if (buttonName == 'buttonNew') {
        //     component.set('v.showFormNew', true);
        // } else if (buttonName == 'buttonClose') {
        //     component.set('v.showFormNew', false);
        // } else if (buttonName == 'buttonSave') {
            
        //     helper.saveRecord(component);
        // }

        switch (buttonName) {
            case 'buttonNew':
                component.set('v.showFormNew', true);
                break;
            case 'buttonClose':
                component.set('v.showFormNew', false);
                component.set('v.editMode', false);
                component.set('v.firstName', '');
                component.set('v.lastName', '');
                component.set('v.company', '');
                component.set('v.email', '');

                component.set('v.recordId', '');
                break;
            case 'buttonSave':
                helper.saveRecord(component);
                break;
        }
        
    },

    handleRowClick: function(component, event, helper) {
        const rowId = event.currentTarget.getAttribute('data-id');
        console.log('Clicked Lead Id: ', rowId);

        const leads = component.get("v.leads");
        const selectedLead = leads.find(lead => lead.Id === rowId);

        if (selectedLead) {
            component.set("v.editMode", true); // distinguish between edit and new
            component.set("v.recordId", selectedLead.Id);

            component.set("v.firstName", selectedLead.FirstName);
            component.set("v.lastName", selectedLead.LastName);
            component.set("v.company", selectedLead.Company);
            component.set("v.email", selectedLead.Email);

            console.log('row is clicked with name: ' + selectedLead.FirstName);
            
            component.set("v.showFormNew", true); // reuse modal
        }
    }

})