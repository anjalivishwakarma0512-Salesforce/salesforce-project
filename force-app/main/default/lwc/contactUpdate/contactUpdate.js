import { LightningElement, api } from 'lwc';

import FIRST_NAME from '@salesforce/schema/Contact.FirstName';
import LAST_NAME from '@salesforce/schema/Contact.LastName';
import EMAIL from '@salesforce/schema/Contact.Email';
import PHONE from '@salesforce/schema/Contact.Phone';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContactUpdate extends LightningElement {

    @api recordId;

    fields = [
        FIRST_NAME,
        LAST_NAME,
        EMAIL,
        PHONE
    ];

    handleSuccess(event) {

        const contactId = event.detail.id;

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: `Contact updated successfully. Contact Id: ${contactId}`,
                variant: 'success'
            })
        );
    }

    handleError(event) {

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: event.detail.message,
                variant: 'error'
            })
        );
    }
}