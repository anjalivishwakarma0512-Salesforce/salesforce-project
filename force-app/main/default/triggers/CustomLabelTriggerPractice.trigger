// Create Contact when Account industry is inside the custom label.

trigger CustomLabelTriggerPractice on Account (after insert) {
	
    List <contact> conToCreate = new List<contact>();
   // List <String> industryList = new List<String>{'Banking','Education'};
    String industryLabel = system.label.industry;
    List<String> splitIndustry = industryLabel.split(',');
    
        try{
            for(Account acc: trigger.new){
            if(industryLabel.contains(acc.Industry)){
                for(Integer i=1; i<=Integer.valueOf(system.label.NumberOfContacts); i++){
                    Contact con = new contact();
                    con.LastName = 'Custom Label Test' +i;
                    con.AccountId = acc.id;
                    conToCreate.add(con);
                }
            }
        }
            insert conToCreate;
        }  
    catch(Exception e){
        system.debug(e.getMessage());
    } 
}