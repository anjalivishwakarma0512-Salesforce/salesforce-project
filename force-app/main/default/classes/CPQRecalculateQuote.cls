public class CPQRecalculateQuote {

   @InvocableMethod(label='CPQ Recalculate Quote')
    public static void recalculate(List<Id> quoteIds) {
        for (Id quoteId : quoteIds) {
            SObject quote = Database.query(
                'SELECT Id, SBQQ__Uncalculated__c FROM SBQQ__Quote__c WHERE Id = :quoteId'
            );
            quote.put('SBQQ__Uncalculated__c', true);
            update quote;
        }
    }
}