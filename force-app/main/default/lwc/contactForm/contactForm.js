import { LightningElement } from 'lwc';

import FIRST_NAME from '@salesforce/schema/Contact.FirstName';
import LAST_NAME from '@salesforce/schema/Contact.LastName';
import EMAIL from '@salesforce/schema/Contact.Email';
import PHONE from '@salesforce/schema/Contact.Phone';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContactForm extends LightningElement {

    fields = [
        FIRST_NAME,
        LAST_NAME,
        EMAIL,
        PHONE
    ];

    showForm = true;

    handleSuccess(event) {

        const contactId = event.detail.id;

        this.showForm = false;

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: `Contact created with ID: ${contactId}`,
                variant: 'success'
            })
        );

        setTimeout(() => {
            this.showForm = true;
        }, 0);
    }
    //setTimeout(..., 0) is being used to give LWC a chance to remove and recreate the lightning-record-form.
    // 0 means "run this after the current JavaScript execution finishes".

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