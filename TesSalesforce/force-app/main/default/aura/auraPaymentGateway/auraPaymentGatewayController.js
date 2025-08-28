({
    doInit: function (component, event, helper) {
        helper.getPaymentData(component);
        helper.getByPaymentMethod(component); // filter
    },

    handleClick: function (component, event, helper) {
        var buttonName = event.getSource().get('v.name');
        console.log('edit mode: ' + component.get('v.editMode'));

        switch (buttonName) {
            case 'buttonNew':
                component.set("v.showFormNew", true);
                break;
            case 'buttonSave' :
                helper.createAccountAndInvoice(component);
                break;
            case 'buttonClose':
                component.set('v.recordId', '');
                component.set('v.customerName', '');
                component.set('v.customerEmail', '');
                component.set('v.customerPhone', '');
                component.set('v.amount', '');
                component.set('v.currency', '');
                component.set('v.status', '');
                component.set('v.paymentMethod', '');
                component.set('v.paymentDate', '');
                component.set('v.dueDate', '');
                component.set('v.description', '');
                if (component.get("v.editMode") === true) {
                    component.set("v.showFormOnRow", false);
                    component.set('v.editMode', false);
                } else {
                    component.set("v.showFormNew", false);
                }

                break;
        }
    },

    handleRowClick: function (component, event, helper) {
        const rowId = event.currentTarget.getAttribute('data-id');
        console.log('Clicked invoice id: ', rowId);

        const invoices = component.get("v.invoices");
        const selectedInvoice = invoices.find(invoice => invoice.id === rowId);

        console.log('selected invoice: ' + selectedInvoice.toString());

        try {
            if (selectedInvoice) {
                component.set("v.editMode", true); // distinguish between edit and new
                component.set("v.recordId", selectedInvoice.id);

                component.set("v.id", selectedInvoice.id);
                component.set("v.customerName", selectedInvoice.customer.first_name);
                component.set("v.customerEmail", selectedInvoice.customer.email);
                component.set("v.status", selectedInvoice.transaction_status.toLowerCase());
                component.set("v.paymentMethod", selectedInvoice.payment_method);
                component.set("v.amount", selectedInvoice.amount.toString());
                // component.set("v.paymentDate", selectedInvoice.paid_date.toString());

                const dueDateString = selectedInvoice.due_date;
                let formattedDateTime = '';
                if (dueDateString) {
                    const dateObj = new Date(dueDateString);
                    const day = String(dateObj.getDate()).padStart(2, '0');
                    const month = String(dateObj.getMonth() + 1).padStart(2, '0'); // Jan = 0
                    const year = dateObj.getFullYear();

                    const hours = String(dateObj.getHours()).padStart(2, '0');
                    const minutes = String(dateObj.getMinutes()).padStart(2, '0');
                    const seconds = String(dateObj.getSeconds()).padStart(2, '0');

                    formattedDateTime = `${day}/${month}/${year} ${hours}:${minutes}:${seconds}`;

                    // formattedDate = `${day}/${month}/${year}`; // Format: DD/MM/YYYY
                }

                component.set("v.dueDate", formattedDateTime);

                console.log('row is clicked with name: ' + selectedInvoice.id);

                component.set("v.showFormOnRow", true);
            }
        } catch (error) {
            console.error(error);
        }
    },

    handleFilterChange: function(component, event, helper) {
        var selectedMethod = component.find("paymentMethodFilter").get("v.value");
        helper.getByPaymentMethod(component, selectedMethod);
    }

})
