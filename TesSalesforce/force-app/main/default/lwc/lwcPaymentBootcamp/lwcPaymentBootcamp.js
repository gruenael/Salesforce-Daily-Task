import { LightningElement, api, track} from 'lwc';


import getInvoices from '@salesforce/apex/BootcampPaymentGatewayController.getInvoices';
import getAccountsForDropdown from '@salesforce/apex/BootcampPaymentGatewayController.getAccountsForDropdown';
import createInvoiceWithAccount from '@salesforce/apex/BootcampPaymentGatewayController.createInvoiceWithAccount';

import { fetchTableHeader } from './lwcPaymentBootcampUtil';

export default class LwcPaymentBootcamp extends LightningElement {

    //variabel global
    @api
    invoices;

    //variabel lokal / private, bisa langsung juga
    @track isClickedNew = false;
    @track isClickedRow = false;

    @track amount = '';
    @track currency = '';
    @track status = '';
    @track paymentMethod = '';
    @track description = '';
    @track customerName = '';
    @track customerPhone = '';
    @track paymentDateTime = '';
    @track expiredDateTime = '';

    accounts = [];
    selectedAccountId = '';

    //Ketika load pertama kali
    connectedCallback() {
        this.fetchInvoice();
        this.getTableHeader();
        this.fetchAccounts();
    }

    // Ketika pindah page, buat delete cookies
    // Bisa reload satuan value aja
    disconnectedCallback() {

    }

    // Ketika menerima value dari page lain
    renderedCallback() {

    }

    //get table header
    @track
    tableHeaders = [];
    getTableHeader() {
        this.tableHeaders = fetchTableHeader();
        console.log("table headers : " + JSON.stringify(this.tableHeaders));
    }

    //client side
    handleClick(event) {
        console.log("handle click");
        const buttonName = event.target.name;
        console.log("button name: " + buttonName);
        
        switch (buttonName) {
            case 'buttonNew':
                this.isClickedNew = true;
                break;
        }
    }

    handleRowClick(event) {
        console.log("handle row click");
        // const rowId = event.currentTarget.dataset.id;
        // console.log("row id: " + rowId);
        // const selectedInvoice = this.invoices.find(inv => inv.id == rowId);
        // console.log("selected invoice: " + JSON.stringify(selectedInvoice));
        this.isClickedRow = true;

        if (selectedInvoice) {
            this.selectedAccountId = selectedInvoice.Account__c;

            this.amount = selectedInvoice.Amount__c;
            this.currency = selectedInvoice.Currency__c;
            this.status = selectedInvoice.Status__c;
            this.paymentMethod = selectedInvoice.Payment_Method__c;
            this.description = selectedInvoice.Payment_Method_Detail__c;

            this.customerName = selectedInvoice.Account__r.Name;
            this.customerPhone = selectedInvoice.Account__r.Phone;

            this.paymentDateTime = selectedInvoice.Payment_Date_Time__c;
            this.expiredDateTime = selectedInvoice.Expired_Date_Time__c;

            this.isClickedRow = true;
        }
    }

    //new modal
    handleClose() {
        this.isClickedNew = false;
        this.isClickedRow = false;
    }

    handleChange(event) {
        const { name, value } = event.target;
        this[name] = value;
    }

    handleSave() {
        createInvoiceWithAccount({
            amount: this.amount,
            currency: this.currency,
            status: this.status,
            paymentMethod: this.paymentMethod,
            description: this.description,
            paymentDateTime: this.paymentDateTime,
            expiredDateTime: this.expiredDateTime,
            accountId: this.selectedAccountId
        })
        .then(newId => {
            console.log('New invoice created with Id: ' + newId);
            this.isClickedNew = false;
            this.fetchInvoice(); // refresh table
        })
        .catch(error => {
            console.error('Error creating invoice: ', error);
        });
    }

    //Account
    handleAccountChange(event) {
        this.selectedAccountId = event.detail.value;
    }

    //Datetime
    handlePaymentDateTimeChange(event) {
        this.paymentDateTime = event.detail.value; // already in ISO format
    }

    handleExpiredDateTimeChange(event) {
        this.expiredDateTime = event.detail.value;
    }

    //call server side
    fetchInvoice() {
        getInvoices()
            .then(result => {
                if (result.length > 0) {
                    this.invoices = result;
                    console.log("invoice from lwc: " + JSON.stringify(result));
                } 
            })
            .catch(error => {
                console.log(error);
            });
    }

    fetchAccounts() {
        getAccountsForDropdown()
            .then(result => {
                this.accounts = result.map(acc => ({
                    label: acc.Name,
                    value: acc.Id
                }));
            })
            .catch(error => {
                console.error('Error fetching accounts:', error);
            });
    }

    //Option for dropdown picklist, kayanya harusnya di util
    get statusOptions() {
        return [
            { label: 'Pending', value: 'pending' },
            { label: 'Paid', value: 'paid' },
            { label: 'Cancel', value: 'cancel' },
            { label: 'Refund', value: 'refund' }
        ];
    }

    get paymentMethodOptions() {
        return [
            { label: '-- Select Method --', value: '' },
            { label: 'Credit Card', value: 'credit_card' },
            { label: 'Bank Transfer', value: 'bank_transfer' },
            { label: 'E-wallet', value: 'e-wallet' }
        ];
    }
}