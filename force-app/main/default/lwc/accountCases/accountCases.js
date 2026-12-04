import { LightningElement, api, wire } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import getCases from '@salesforce/apex/CaseController.getCases';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AccountCases extends LightningElement {
    @api recordId;

    cases = [];
    draftValues = [];
    wiredCasesResult;

    columns = [
        {
            label: 'Case Number',
            fieldName: 'CaseNumber'
        },
        {
            label: 'Subject',
            fieldName: 'Subject',
            editable: true
        },
        {
            label: 'Status',
            fieldName: 'Status',
            editable: true
        },
        {
            label: 'Priority',
            fieldName: 'Priority',
            editable: true
        }
    ];

    @wire(getCases, { accountId: '$recordId' })
    wiredCases(result) {
        this.wiredCasesResult = result;

        if (result.data) {
            this.cases = result.data;
        }
    }

    async handleSave(event) {
        const drafts = event.detail.draftValues;

        try {
            const recordInputs = drafts.map(draft => ({
                fields: {
                    Id: draft.Id,
                    ...draft
                }
            }));

            await Promise.all(
                recordInputs.map(recordInput =>
                    updateRecord(recordInput)
                )
            );

            // Clear inline-edit state
            this.draftValues = [];

            // Refresh data from Salesforce
            await refreshApex(this.wiredCasesResult);

            this.showToast(
                'Success',
                'Case updated successfully',
                'success'
            );

        } catch (error) {
            this.showToast(
                'Error',
                error.body?.message || 'Error updating case',
                'error'
            );
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}