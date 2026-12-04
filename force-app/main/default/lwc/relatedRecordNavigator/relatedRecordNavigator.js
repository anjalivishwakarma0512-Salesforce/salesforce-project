import { LightningElement, api, wire } from 'lwc';

import { NavigationMixin } from 'lightning/navigation';

import getRelatedOpportunities
    from '@salesforce/apex/RelatedRecordNavigatorController.getRelatedOpportunities';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class RelatedRecordNavigator extends NavigationMixin(
    LightningElement
) {

    @api recordId;

    opportunities = [];

    error;

    isLoading = true;

    /*
     * Stores record IDs that have already been opened.
     *
     * Set provides O(1) lookup, which is efficient even
     * when we have many records.
     */
    openedRecords = new Set();

    /*
     * Load related Opportunities.
     */
    @wire(getRelatedOpportunities, {
        accountId: '$recordId'
    })
    wiredOpportunities({ data, error }) {

        this.isLoading = false;

        if (data) {

            this.opportunities = data;

            this.error = undefined;

        } else if (error) {

            this.opportunities = [];

            this.error = error;

            console.error(
                'Error loading opportunities:',
                error
            );
        }
    }

    /*
     * Open Opportunity in a new browser tab.
     */
    handleOpenRecord(event) {

        const recordId = event.currentTarget.dataset.recordId;

        if (!recordId) {
            return;
        }

        /*
         * Check whether this record was already opened.
         */
        if (this.openedRecords.has(recordId)) {

            this.showToast(
                'Already Opened',
                'This record has already been opened.',
                'info'
            );

            return;
        }

        /*
         * Generate Salesforce record URL.
         */
        this[NavigationMixin.GenerateUrl]({

            type: 'standard__recordPage',

            attributes: {
                recordId: recordId,
                objectApiName: 'Opportunity',
                actionName: 'view'
            }

        })
        .then(url => {

            /*
             * Mark as opened only after URL generation succeeds.
             */
            this.openedRecords.add(recordId);

            /*
             * Open record in a new browser tab.
             */
            window.open(url, '_blank');

        })
        .catch(error => {

            console.error(
                'Error generating record URL:',
                error
            );

            /*
             * Allow retry if URL generation failed.
             */
            this.openedRecords.delete(recordId);

            this.showToast(
                'Error',
                'Unable to open the record.',
                'error'
            );
        });
    }

    /*
     * Returns true when records are available.
     */
    get hasOpportunities() {

        return (
            !this.isLoading &&
            !this.error &&
            this.opportunities.length > 0
        );
    }

    /*
     * Returns true when there are no records.
     */
    get showNoRecords() {

        return (
            !this.isLoading &&
            !this.error &&
            this.opportunities.length === 0
        );
    }

    /*
     * Extract a readable error message.
     */
    get errorMessage() {

        if (!this.error) {
            return '';
        }

        if (this.error.body) {

            if (Array.isArray(this.error.body)) {
                return this.error.body
                    .map(item => item.message)
                    .join(', ');
            }

            return this.error.body.message;
        }

        return this.error.message || 'Unknown error';
    }

    /*
     * Show toast message.
     */
    showToast(title, message, variant) {

        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}