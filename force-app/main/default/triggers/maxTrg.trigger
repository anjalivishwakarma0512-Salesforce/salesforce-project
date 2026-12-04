// Business Use Case: A Sales Organization wants to track the largest Opportunity associated with each of its Accounts. 
// This information could be used to prioritize sales efforts, allocate resources, or identify opportunities for cross-selling or upselling.

// Pre Work: Create a Custom field on Account Object named maxOpp__c (Text) to store Opportunity Name.

trigger maxTrg on Opportunity (after insert, after Update, after Delete, after Undelete)
{
    if(trigger.isAfter && trigger.isUpdate)
    {
        trgHandler.trgMethod(trigger.new,trigger.oldMap);
    }
    
    else if(trigger.isAfter && trigger.isDelete)
    {
        trgHandler.trgMethod(trigger.old,null);
    }
    
    else
    {
        trgHandler.trgMethod(trigger.new,null);
    }
}