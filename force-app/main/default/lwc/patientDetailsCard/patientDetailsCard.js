import { LightningElement, wire } from 'lwc';

import {
    subscribe,
    unsubscribe,
    MessageContext
} from 'lightning/messageService';

import PATIENT_SELECTION_CHANNEL
    from '@salesforce/messageChannel/PatientSelection__c';

import getPatientDetails
    from '@salesforce/apex/PatientController.getPatientDetails';


export default class PatientDetailsCard extends LightningElement {

    subscription = null;

    patientId;
    patient;


    @wire(MessageContext)
    messageContext;


    connectedCallback() {

        this.subscribeToMessageChannel();

    }


    subscribeToMessageChannel() {

        if (this.subscription) {
            return;
        }

        this.subscription = subscribe(
            this.messageContext,
            PATIENT_SELECTION_CHANNEL,
            (message) => this.handlePatientSelection(message)
        );

    }


    handlePatientSelection(message) {

        console.log(
            'Received Patient Id:',
            message.patientId
        );

        this.patientId = message.patientId;

        this.loadPatientDetails();

    }


    loadPatientDetails() {

        if (!this.patientId) {
            return;
        }

        getPatientDetails({
            patientId: this.patientId
        })
        .then(result => {

            this.patient = result;

        })
        .catch(error => {

            console.error(
                'Error loading patient details:',
                error
            );

            this.patient = undefined;

        });

    }


    disconnectedCallback() {

        this.unsubscribeFromMessageChannel();

    }


    unsubscribeFromMessageChannel() {

        if (this.subscription) {

            unsubscribe(this.subscription);

            this.subscription = null;

        }

    }

}