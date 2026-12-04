// Import methods to get object information and picklist values
import {
    getObjectInfo,
    getPicklistValues
} from "lightning/uiObjectInfoApi";

// Import Lightning Web Component features
import { LightningElement, wire, api } from "lwc";

// Import Case object and its fields
import CASE_OBJECT from "@salesforce/schema/Case";
import CASE_ID from "@salesforce/schema/Case.Id";
import STATUS_FIELD from "@salesforce/schema/Case.Status";

// Import methods to retrieve and update Salesforce records
import {
    getFieldValue,
    getRecord,
    updateRecord,
    notifyRecordUpdateAvailable
} from "lightning/uiRecordApi";

// Import EMP API methods to subscribe to Platform Events
import {
    subscribe,
    unsubscribe,
    onError,
    setDebugFlag,
    isEmpEnabled
} from "lightning/empApi";

// Import toast event to display success or error messages
import { ShowToastEvent } from "lightning/platformShowToastEvent";


export default class CaseProgressIndicator extends LightningElement {

    // Store the available Case Status picklist values
    statusOptions;

    // Salesforce Case record ID passed to this component
    @api recordId;

    // Store the current Case Status
    caseStatusValue;

    // Platform Event channel name
    channelName = "/event/Case_Details__e";

    // Store Platform Event subscription information
    subscription = {};


    // --------------------------------------------------
    // GET CASE OBJECT INFORMATION
    // --------------------------------------------------

    // Fetch Case object metadata
    @wire(getObjectInfo, {
        objectApiName: CASE_OBJECT
    })
    objectInfo;


    // --------------------------------------------------
    // GET CASE STATUS PICKLIST VALUES
    // --------------------------------------------------

    // Fetch Status picklist values using the default record type
    @wire(getPicklistValues, {
        recordTypeId: "$objectInfo.data.defaultRecordTypeId",
        fieldApiName: STATUS_FIELD
    })
    picklistFunction({ data, error }) {

        if (data) {

            // Store all available Case Status picklist values
            console.log("Picklist Data:", data);

            this.statusOptions = data.values;

        } else if (error) {

            // Log an error if picklist values cannot be retrieved
            console.log("Error while fetching picklist", error);

        }
    }


    // --------------------------------------------------
    // GET CURRENT CASE STATUS
    // --------------------------------------------------

    // Fetch the Case record using the record ID
    @wire(getRecord, {
        recordId: "$recordId",
        fields: [STATUS_FIELD]
    })
    getRecordOutput({ data, error }) {

        if (data) {

            // Get the current Status field value from the Case record
            this.caseStatusValue = getFieldValue(data, STATUS_FIELD);

        } else if (error) {

            // Log an error if Case record cannot be retrieved
            console.log(error, "Error while fetching data");

        }
    }


    // --------------------------------------------------
    // COMPONENT INITIALIZATION
    // --------------------------------------------------

    connectedCallback() {

        // Subscribe to the Platform Event when the component loads
        this.handleSubscribe();

        // Register an error listener for Platform Events
        this.registerErrorListener();

    }


    // --------------------------------------------------
    // SUBSCRIBE TO PLATFORM EVENT
    // --------------------------------------------------

    handleSubscribe() {

        // Callback function executed whenever a new Platform Event is received
        const messageCallback = (response) => {

            console.log(
                "New message received: ",
                JSON.stringify(response)
            );

            // Process the received Platform Event response
            this.handleEventResponse(response);

        };


        // Subscribe to the Platform Event channel
        // -1 means receive only new events from the current point onward
        subscribe(
            this.channelName,
            -1,
            messageCallback
        ).then((response) => {

            // Log subscription information
            console.log(
                "Subscription request sent to: ",
                JSON.stringify(response.channel)
            );

            // Store subscription details for future unsubscribe operation
            this.subscription = response;

        });

    }


    // --------------------------------------------------
    // REGISTER PLATFORM EVENT ERROR LISTENER
    // --------------------------------------------------

    registerErrorListener() {

        // Listen for errors received from the EMP API
        onError((error) => {

            console.log(
                "Received error from server: ",
                JSON.stringify(error)
            );

        });

    }


    // --------------------------------------------------
    // UNSUBSCRIBE FROM PLATFORM EVENT
    // --------------------------------------------------

    disconnectedCallback() {

        // Unsubscribe when the component is removed from the page
        unsubscribe(
            this.subscription,
            (response) => {

                console.log(
                    "unsubscribe() response: ",
                    JSON.stringify(response)
                );

            }
        );

    }


    // --------------------------------------------------
    // HANDLE RECEIVED PLATFORM EVENT
    // --------------------------------------------------

    async handleEventResponse(response) {

        // Log the complete Platform Event response
        console.log(
            "Response from Platform Event:",
            JSON.stringify(response)
        );

        // Check whether response contains event data
        if (response.hasOwnProperty("data")) {

            let jsonObj = response.data;

            // Check whether the event contains a payload
            if (jsonObj.hasOwnProperty("payload")) {

                // Extract Case ID from Platform Event payload
                let responseCaseId = response.data.payload.Case_Id__c;

                // Extract Case Status from Platform Event payload
                let responseCaseStatus = response.data.payload.Case_Status__c;


                // --------------------------------------------------
                // PREPARE CASE RECORD UPDATE
                // --------------------------------------------------

                let fields = {};

                // Assign the Case ID to the record ID field
                fields[CASE_ID.fieldApiName] = responseCaseId;

                // Assign the new Status value
                fields[STATUS_FIELD.fieldApiName] = responseCaseStatus;


                // Prepare the record input for updateRecord()
                let recordInput = {
                    fields: fields
                };


                // --------------------------------------------------
                // UPDATE CASE RECORD
                // --------------------------------------------------

                // Update the Case Status in Salesforce
                await updateRecord(recordInput);


                // Notify Lightning Data Service that the record has changed
                await notifyRecordUpdateAvailable([
                    { recordId: this.recordId }
                ]);


                // --------------------------------------------------
                // DISPLAY SUCCESS TOAST MESSAGE
                // --------------------------------------------------

                const event = new ShowToastEvent({

                    title: "Success",

                    message: `Case Status is set to ${responseCaseStatus}`,

                    variant: "success"

                });

                // Display the toast notification
                this.dispatchEvent(event);

            }

        }

    }

}