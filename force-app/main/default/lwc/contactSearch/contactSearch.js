// I use debouncing in LWC search to prevent an Apex call for every keystroke. 
// I clear the previous timer using clearTimeout() and start a new setTimeout() of 300 milliseconds. 
// If the user stops typing for 300 milliseconds, only then I call Apex. 
// This reduces unnecessary server calls and improves performance.
//What debouncing does

// Without debounce:

// User types: A → Apex call
// User types: An → Apex call
// User types: Anj → Apex call
// User types: Anja → Apex call

// With 300ms debounce:

// User types: A
// User types: An
// User types: Anj
// User types: Anja
//        ↓
// Wait 300ms
//        ↓
// One Apex call

// This reduces unnecessary server calls.

import { LightningElement } from 'lwc';

import searchContacts from '@salesforce/apex/ContactController.searchContacts';
import deleteContact from '@salesforce/apex/ContactController.deleteContact';

import { updateRecord } from 'lightning/uiRecordApi';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';


// -----------------------------------------
// DATATABLE COLUMNS
// -----------------------------------------

const COLUMNS = [

    {
        label: 'First Name',
        fieldName: 'FirstName',
        editable: true
    },

    {
        label: 'Last Name',
        fieldName: 'LastName',
        editable: true
    },

    {
        label: 'Email',
        fieldName: 'Email',
        type: 'email',
        editable: true
    },

    {
        label: 'Phone',
        fieldName: 'Phone',
        type: 'phone',
        editable: true
    },

    {
        type: 'button',
        typeAttributes: {
            label: 'Delete',
            name: 'delete',
            variant: 'destructive'
        }
    }

];


export default class ContactSearch extends LightningElement {

    searchKey = '';

    contacts = [];

    columns = COLUMNS;

    isLoading = false;

    searchTimeout;


    // -----------------------------------------
    // DELETE MODAL
    // -----------------------------------------

    showDeleteModal = false;

    selectedContactId;


    // -----------------------------------------
    // SEARCH
    // -----------------------------------------

    handleSearch(event) {

        this.searchKey = event.target.value;

        // Cancel previous timer
        clearTimeout(this.searchTimeout);


        // Empty search
        if (!this.searchKey.trim()) {

            this.contacts = [];

            this.isLoading = false;

            return;
        }


        // Minimum 2 characters
        if (this.searchKey.trim().length < 2) {

            this.contacts = [];

            this.isLoading = false;

            return;
        }


        this.isLoading = true;


        // Debounce
        this.searchTimeout = setTimeout(() => {

            this.searchContacts();

        }, 300);

    }


    // -----------------------------------------
    // SEARCH CONTACTS
    // -----------------------------------------

    searchContacts() {

        searchContacts({
            searchKey: this.searchKey
        })

        .then(result => {

            this.contacts = result;

        })

        .catch(error => {

            this.contacts = [];

            this.showToast(
                'Error',
                error.body?.message || 'Error searching contacts',
                'error'
            );

        })

        .finally(() => {

            this.isLoading = false;

        });

    }


    // -----------------------------------------
    // INLINE EDIT
    // -----------------------------------------

    handleSave(event) {

        const draftValues = event.detail.draftValues; // contains the values that the user changed.


        const recordInputs = draftValues.map(draft => { // map() loops through every edited record.

            const fields = { ...draft }; //spread operator : It's basically making a copy of the object.

            return {
                fields: fields // Return the format required by updateRecord()
            };

        });


        // Update all edited records //  Promise.all() waits for all update operations to finish.
        Promise.all(
            recordInputs.map(recordInput =>
                updateRecord(recordInput)
            )
        )

        .then(() => {

            this.showToast(
                'Success',
                'Contact updated successfully',
                'success'
            );


            // Clear pencil/draft values
            const datatable =
                this.template.querySelector( //This finds the <lightning-datatable> in your HTML.
                    'lightning-datatable'
                );

            if (datatable) {
                datatable.draftValues = [];
            }


            // Refresh local data
            this.contacts = this.contacts.map(contact => {

                const editedContact = draftValues.find(
                    draft => draft.Id === contact.Id
                );

                if (editedContact) {

                    return {
                        ...contact,
                        ...editedContact
                    };

                }

                return contact;

            });

        })

        .catch(error => {

            this.showToast(
                'Error',
                error.body?.message ||
                'Error updating contact',
                'error'
            );

        });

    }


    // -----------------------------------------
    // ROW ACTION
    // -----------------------------------------

    handleRowAction(event) {

        const actionName =
            event.detail.action.name;

        const row =
            event.detail.row;


        if (actionName === 'delete') {

            this.selectedContactId = row.Id;

            this.showDeleteModal = true;

        }

    }


    // -----------------------------------------
    // CANCEL DELETE
    // -----------------------------------------

    handleCancelDelete() {

        this.showDeleteModal = false;

        this.selectedContactId = null;

    }


    // -----------------------------------------
    // CONFIRM DELETE
    // -----------------------------------------

    handleConfirmDelete() {

        this.showDeleteModal = false;

        this.deleteRecord(
            this.selectedContactId
        );

    }


    // -----------------------------------------
    // DELETE CONTACT
    // -----------------------------------------

    deleteRecord(contactId) {

        deleteContact({
            contactId: contactId
        })

        .then(() => {


            // Remove deleted contact
            // from local datatable

            this.contacts = this.contacts.filter(
                contact =>
                    contact.Id !== contactId
            );


            this.showToast(
                'Success',
                'Contact deleted successfully',
                'success'
            );


            this.selectedContactId = null;

        })

        .catch(error => {

            this.showToast(
                'Error',
                error.body?.message ||
                'Error deleting contact',
                'error'
            );

        });

    }


    // -----------------------------------------
    // NO RESULTS
    // -----------------------------------------

    get showNoResults() {

        return (
            this.searchKey.trim().length >= 2 &&
            !this.isLoading &&
            this.contacts.length === 0
        );

    }


    // -----------------------------------------
    // TOAST
    // -----------------------------------------

    showToast(
        title,
        message,
        variant
    ) {

        this.dispatchEvent(
            new ShowToastEvent({

                title: title,

                message: message,

                variant: variant

            })
        );

    }


    // -----------------------------------------
    // CLEANUP
    // -----------------------------------------

    disconnectedCallback() {

        clearTimeout(
            this.searchTimeout
        );

    }

}

// clearTimeout() cancels the previously scheduled timer. 
// In debouncing, I use it to cancel the previous search timer whenever the user types again,
//  so Apex is called only after the user stops typing for the specified delay.