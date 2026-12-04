import { LightningElement } from 'lwc';
import getContacts from '@salesforce/apex/ContactPaginationController.getContacts';

export default class ContactInfiniteList extends LightningElement {

    contacts = [];

    lastContactId = null;

    hasMore = true;

    isLoading = false;

    isInitialLoading = true;

    columns = [
        {
            label: 'First Name',
            fieldName: 'FirstName',
            type: 'text'
        },
        {
            label: 'Last Name',
            fieldName: 'LastName',
            type: 'text'
        },
        {
            label: 'Email',
            fieldName: 'Email',
            type: 'email'
        },
        {
            label: 'Phone',
            fieldName: 'Phone',
            type: 'phone'
        },
        {
            label: 'Account',
            fieldName: 'accountName',
            type: 'text'
        }
    ];

    connectedCallback() {
        this.loadContacts();
    }

    async loadContacts() {

        // Prevent duplicate requests
        if (this.isLoading || !this.hasMore) {
            return;
        }

        this.isLoading = true;

        try {

            const result = await getContacts({
                lastContactId: this.lastContactId
            });

            const newRecords = result.records.map(contact => {

                return {
                    ...contact,
                    accountName: contact.Account
                        ? contact.Account.Name
                        : ''
                };

            });

            // Append new records
            this.contacts = [
                ...this.contacts,
                ...newRecords
            ];

            // Save cursor
            this.lastContactId = result.nextCursor;

            // Determine whether another page exists
            this.hasMore = result.hasMore;

        } catch (error) {

            console.error(
                'Error loading Contacts',
                error
            );

        } finally {

            this.isLoading = false;
            this.isInitialLoading = false;
        }
    }

    handleLoadMore() {

        // IMPORTANT:
        // Do NOT use event.target.isLoading.
        // The datatable is already controlled by is-loading={isLoading}.

        this.loadContacts();
    }

    get hasRecords() {
        return this.contacts.length > 0;
    }

    get showNoRecords() {
        return !this.isInitialLoading &&
               this.contacts.length === 0;
    }
}