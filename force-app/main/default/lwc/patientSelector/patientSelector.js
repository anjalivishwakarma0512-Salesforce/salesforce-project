import { LightningElement } from 'lwc';

import { wire } from 'lwc';

import {MessageContext, publish} from 'lightning/messageService';

import PATIENT_SELECTION_CHANNEL from '@salesforce/messageChannel/PatientSelection__c';

import searchPatients from '@salesforce/apex/PatientController.searchPatients';

export default class PatientSelector extends LightningElement {

    searchKey = '';
    patients = [];

    columns = [
        {
            label: 'Patient Name',
            fieldName: 'Name'
        },
        {
            label: 'Date of Birth',
            fieldName: 'Date_of_Birth__c',
            type: 'date'
        },
        {
            label: 'Phone',
            fieldName: 'Phone__c'
        },
        {
            type: 'button',
            typeAttributes: {
                label: 'Select',
                name: 'select',
                variant: 'brand'
            }
        }
    ];

    @wire(MessageContext)
    messageContext;


    handleSearch(event) {

        this.searchKey = event.target.value;

        if (!this.searchKey || this.searchKey.length < 2) {
            this.patients = [];
            return;
        }

        searchPatients({
            searchKey: this.searchKey
        })
        .then(result => {
            this.patients = result;
        })
        .catch(error => {
            console.error('Patient search error:', error);
            this.patients = [];
        });
    }


    handleRowAction(event) {

        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'select') {
            this.publishPatient(row);
        }
    }


    publishPatient(patient) {

        const message = {
            patientId: patient.Id,
            patientName: patient.Name
        };

        publish(
            this.messageContext,
            PATIENT_SELECTION_CHANNEL,
            message
        );
    }


    get showNoResults() {
        return this.searchKey &&
               this.searchKey.length >= 2 &&
               this.patients.length === 0;
    }
}