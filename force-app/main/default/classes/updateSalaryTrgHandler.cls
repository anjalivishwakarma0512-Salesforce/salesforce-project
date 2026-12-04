public class updateSalaryTrgHandler
{
    public static void trgMethod(List<Employee__c> empList,Map<Id,Employee__c> oldMap)
    {
        Set<Id> parentIds = new Set<Id>();
        
        if(!empList.isEmpty())
        {
            for(Employee__c newEmp : empList)
            {
                if(oldMap != null)
                {
                    Employee__c oldEmp = oldMap.get(newEmp.Id);
                    
                    if(oldEmp.Tech_Firm__c != newEmp.Tech_Firm__c)
                    {
                        parentIds.add(oldEmp.Tech_Firm__c);
                        parentIds.add(newEmp.Tech_Firm__c);
                    }
                    else
                    {
                        parentIds.add(newEmp.Tech_Firm__c);
                    }
                }
                else
                {
                    parentIds.add(newEmp.Tech_Firm__c);
                }
            }
        }
        
        List<AggregateResult> aggrList = [Select Tech_Firm__c tfId, max(Salary__c) maxSalary, min(Salary__c) minSalary
                                          from Employee__c where Tech_Firm__c IN : parentIds group by Tech_Firm__c];
        
        Map<Id,Tech_Firm__c> mapToUpdate = new Map<Id,Tech_Firm__c>();
        
        for(Id ids : parentIds)
        {
            Tech_Firm__c tf = new Tech_Firm__c();
            tf.Id = ids;
            tf.Max_Salary__c = 0;
            tf.Min_Salary__c = 0;
            mapToUpdate.put(tf.Id,tf);
        }
        
        if(!aggrList.isEmpty())
        {
            for(AggregateResult aggr : aggrList)
            {
                Tech_Firm__c tf = new Tech_Firm__c();
                tf.Id = (Id)aggr.get('tfId');
                tf.Max_Salary__c = (Decimal)aggr.get('maxSalary');
                tf.Min_Salary__c = (Decimal)aggr.get('minSalary');
                
                mapToUpdate.put(tf.Id,tf);
            }
        }
        
        if(!mapToUpdate.isEmpty())
        {
            update mapToUpdate.values();
        }
    }
}