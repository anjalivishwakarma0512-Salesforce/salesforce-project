// Business Use Case: Your Company ABC Corp. wants to keep track of the highest and lowest salaries 
// paid by each of its tech firms to gain insights into how salaries are distributed across 
// different parts of the organization and take appropriate actions to ensure that employee salaries are fair and equitable.

trigger updateSalary on Employee__c (after insert,after Update,after Delete,after Undelete)
{
    if(trigger.isAfter && trigger.isUpdate)
    {
        updateSalaryTrgHandler.trgMethod(trigger.new,trigger.oldMap);
    }
    
    else if(trigger.isAfter && trigger.isDelete)
    {
        updateSalaryTrgHandler.trgMethod(trigger.old,null);
    }
    
    else
    {
        updateSalaryTrgHandler.trgMethod(trigger.new,null);
    }
}