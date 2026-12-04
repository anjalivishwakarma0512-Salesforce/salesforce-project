// Purpose: This batch class fetches all Accounts whose Industry is Energy and tries to update their Name field to null. 
// Since Account Name is a required field, the update fails and generates a BatchApexErrorEvent.

public with sharing class PEBatchClassForDemo 
    implements Database.Batchable<sObject>, Database.RaisesPlatformEvents {

    // start() method executes first when the batch job starts.
    // It fetches the records that need to be processed.
    public Database.QueryLocator start(Database.BatchableContext bc) {

        // QueryLocator is used to retrieve a large number of records.
        // Here, we are fetching Accounts whose Industry is Energy.
        return Database.getQueryLocator(
            'SELECT Id, Name, Industry FROM Account WHERE Industry = \'Energy\''
        );
    }

    // execute() method runs for every batch of records.
    // Salesforce divides the retrieved records into smaller groups.
    public void execute(Database.BatchableContext bc, List<Account> accList) {

        // Loop through each Account record in the current batch.
        for (Account acc : accList) {

            // Setting Account Name to null intentionally.
            // Account Name is a required field, so this will cause an error during update.
            acc.Name = null;
        }

        // Trying to update all Account records in the current batch.
        // This DML operation fails because Name cannot be null.
        // Since the class implements Database.RaisesPlatformEvents,
        // Salesforce can publish BatchApexErrorEvent when the batch scope fails.
        update accList;
    }

    // finish() method executes once after all batch processing is completed.
    public void finish(Database.BatchableContext bc) {

        // Display a debug message in the Debug Logs.
        System.debug('Batch Class Completed************');
    }
}