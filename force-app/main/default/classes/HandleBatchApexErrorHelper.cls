// Purpose: This helper class identifies which batch class generated the error, gets the failed record IDs, and creates Task records to log the errors.

public class HandleBatchApexErrorHelper {

    // This method receives all Batch Apex error events from the trigger.
    public static void afterInsert(List<BatchApexErrorEvent> errorEventList) {

        // Create a Set to store unique AsyncApexJob IDs.
        // Set automatically avoids duplicate IDs.
        Set<Id> AsyncApexJobIdSet = new Set<Id>();

        // Loop through all received error events.
        for (BatchApexErrorEvent batchApexError : errorEventList) {

            // Get the AsyncApexJobId associated with the failed batch job.
            // This ID identifies the asynchronous Apex job.
            AsyncApexJobIdSet.add(batchApexError.AsyncApexJobId);
        }

        // Create a Map to store AsyncApexJob records.
        // Map key = AsyncApexJob ID.
        // Map value = AsyncApexJob record.
        Map<Id, AsyncApexJob> jobs = new Map<Id, AsyncApexJob>(

            // Query AsyncApexJob to get the Apex class name
            // associated with each failed batch job.
            [
                SELECT Id, ApexClass.Name
                FROM AsyncApexJob
                WHERE Id IN :AsyncApexJobIdSet
            ]
        );

        // Create a list to store Task records that will be created.
        List<Task> taskList = new List<Task>();

        // Loop through each Batch Apex error event.
        for (BatchApexErrorEvent evt : errorEventList) {

            // Get the corresponding AsyncApexJob record from the Map.
            // AsyncApexJobId is used as the Map key.
            AsyncApexJob jobDetails = jobs.get(evt.AsyncApexJobId);

            // Get the Apex class name that generated the error.
            String apexClassName = jobDetails.ApexClass.Name;

            // Check whether the error belongs to our demo batch class.
            if (apexClassName == 'PEBatchClassForDemo') {

                // JobScope contains the IDs of records in the failed batch scope.
                // split(',') separates the comma-separated IDs into individual values.
                for (String item : evt.JobScope.split(',')) {

                    // Create a new Task record for the failed Account.
                    Task taskItem = new Task();

                    // Convert the String Account ID into Salesforce Id format.
                    // WhatId connects the Task to the Account record.
                    taskItem.WhatId = (Id) item;

                    // Store the exception type as the Task subject.
                    // Example: System.DmlException.
                    taskItem.Subject = evt.ExceptionType;

                    // Add a description explaining why this Task was created.
                    taskItem.Description = 'Error Logged by BatchClassForDemo';

                    // Add the Task to the list.
                    // We insert all Tasks together later.
                    taskList.add(taskItem);
                }
            }
        }

        // Try to insert all Task records.
        try {

            // Insert all Tasks in a single DML operation.
            insert taskList;

        } catch (Exception ex) {

            // If Task insertion fails, catch the exception
            // so that the error can be written in the Debug Logs.
            System.debug('Exception while creating task ' + ex.getMessage());
        }
    }
}