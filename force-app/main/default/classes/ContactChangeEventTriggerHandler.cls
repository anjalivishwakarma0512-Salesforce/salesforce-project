public class ContactChangeEventTriggerHandler {
    public static void afterInsert(List<ContactChangeEvent> ContactChangeEventList){
        
        List<Task> taskList = new  List<Task>();
        
        for(ContactChangeEvent event : ContactChangeEventList){
            System.debug('event ==> ' + event); 
            EventBus.ChangeEventHeader header = event.ChangeEventHeader;
            System.debug('header ==> ' + header);
            
            if(header.changeType == 'CREATE'){
                //create task
                for(String recordId : header.recordids){
                    Task tsk = new Task();
                    tsk.Subject = 'New Contact is Created - Kindly do the action';
                    tsk.OwnerId = header.commituser; // who is doing the changes
                    tsk.whoId = recordId;
                    taskList.add(tsk);
				}
                
            }else if(header.changeType == 'UPDATE'){
                for(String field : header.changedfields){
                    if(field == 'Email'){
                        //create task
                        for(String recordId : header.recordids){
                            Task tsk = new Task();
                            tsk.Subject = 'Email Address of Contact is changed - Kindly do the action';
                            tsk.OwnerId = header.commituser; // who is doing the changes
                            tsk.whoId = recordId;
                            taskList.add(tsk);
                        }
                    }
                }
            }
        }
        
        if(taskList.size() > 0){
            try{
                insert taskList;
            }
            catch(Exception ex){
                System.debug('Task Creation Failed '+ex.getMessage());
            }
        }
    }
}