//Purpose: This trigger listens for BatchApexErrorEvent records. 
//Whenever a batch execution scope fails, Salesforce publishes this platform event and the trigger gets executed.
// Trigger on BatchApexErrorEvent platform event.
// It executes after Salesforce publishes an error event.
trigger HandleBatchApexError on BatchApexErrorEvent (after insert) {

    // Check whether the trigger is running after records are inserted.
    if (Trigger.isAfter && Trigger.isInsert) {

        // Pass all received error events to the helper class.
        // We keep the actual processing logic inside the helper class
        // instead of writing everything inside the trigger.
        HandleBatchApexErrorHelper.afterInsert(Trigger.new);
    }
}