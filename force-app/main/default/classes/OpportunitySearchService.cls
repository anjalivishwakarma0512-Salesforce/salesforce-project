public class OpportunitySearchService {

    public class SearchInput {
        @InvocableVariable(label='Search Value' required=true)
        public String searchValue;
    }

    public class SearchOutput {
        @InvocableVariable(label='Results')
        public String results;
        
        @InvocableVariable(label='Record Count')
        public Integer recordCount;
        
        @InvocableVariable(label='Found')
        public Boolean found;
    }

    @InvocableMethod(label='Search Opportunities'
                     description='Search opportunities by any field value')
    public static List<SearchOutput> searchOpportunities(
                                     List<SearchInput> inputs) {
        
        List<SearchOutput> outputs = new List<SearchOutput>();
        
        for (SearchInput input : inputs) {
            SearchOutput output = new SearchOutput();
            String val = input.searchValue.trim();
            
            List<Opportunity> opps = new List<Opportunity>();
            
            try {
                // Search by Grade (A, B or C)
                if (val.length() == 1 && 
                    (val.equalsIgnoreCase('A') || 
                     val.equalsIgnoreCase('B') || 
                     val.equalsIgnoreCase('C'))) {
                    opps = [SELECT Name, StageName, Amount, 
                                   CloseDate, Probability,
                                   Deal_Score__c, Deal_Grade__c
                            FROM Opportunity
                            WHERE Deal_Grade__c = :val.toUpperCase()
                            ORDER BY Deal_Score__c DESC
                            LIMIT 10];
                }
                
                // Search by Score or Probability (number 1-100)
                else if (val.isNumeric() && 
                         Integer.valueOf(val) <= 100) {
                    Integer numVal = Integer.valueOf(val);
                    opps = [SELECT Name, StageName, Amount,
                                   CloseDate, Probability,
                                   Deal_Score__c, Deal_Grade__c
                            FROM Opportunity
                            WHERE Deal_Score__c = :numVal
                            OR Probability = :numVal
                            ORDER BY Deal_Score__c DESC
                            LIMIT 10];
                }
                
                // Search by Amount (large number)
                else if (val.isNumeric() && 
                         Integer.valueOf(val) > 100) {
                    Decimal amtVal = Decimal.valueOf(val);
                    opps = [SELECT Name, StageName, Amount,
                                   CloseDate, Probability,
                                   Deal_Score__c, Deal_Grade__c
                            FROM Opportunity
                            WHERE Amount = :amtVal
                            ORDER BY Deal_Score__c DESC
                            LIMIT 10];
                }
                
                // Search by Stage name
                else if (val.equalsIgnoreCase('Proposal') ||
                         val.equalsIgnoreCase('Negotiation') ||
                         val.equalsIgnoreCase('Needs Analysis') ||
                         val.equalsIgnoreCase('Closed Won') ||
                         val.equalsIgnoreCase('Value Proposition') ||
                         val.equalsIgnoreCase('Proposal/Price Quote') ||
                         val.equalsIgnoreCase('Negotiation/Review')) {
                    String likeVal = '%' + val + '%';
                    opps = [SELECT Name, StageName, Amount,
                                   CloseDate, Probability,
                                   Deal_Score__c, Deal_Grade__c
                            FROM Opportunity
                            WHERE StageName LIKE :likeVal
                            ORDER BY Deal_Score__c DESC
                            LIMIT 10];
                }
                
                // Search by Date (format DD/MM/YYYY)
                else if (val.contains('/') && val.length() == 10) {
                    List<String> parts = val.split('/');
                    if (parts.size() == 3) {
                        Date searchDate = Date.newInstance(
                            Integer.valueOf(parts[2]),
                            Integer.valueOf(parts[1]),
                            Integer.valueOf(parts[0])
                        );
                        opps = [SELECT Name, StageName, Amount,
                                       CloseDate, Probability,
                                       Deal_Score__c, Deal_Grade__c
                                FROM Opportunity
                                WHERE CloseDate = :searchDate
                                ORDER BY Deal_Score__c DESC
                                LIMIT 10];
                    }
                }
                
                // Search by Opportunity Name (default)
                else {
                    String likeVal = '%' + val + '%';
                    opps = [SELECT Name, StageName, Amount,
                                   CloseDate, Probability,
                                   Deal_Score__c, Deal_Grade__c
                                   
                            FROM Opportunity
                            WHERE Name LIKE :likeVal
                            ORDER BY Deal_Score__c DESC
                            LIMIT 10];
                }
                
                // Format results
                if (opps.isEmpty()) {
                    output.found = false;
                    output.recordCount = 0;
                    output.results = 'No opportunities found ' +
                                     'matching: ' + val;
                } else {
                    output.found = true;
                    output.recordCount = opps.size();
                    
                    String resultText = 'Found ' + opps.size() + 
                                        ' opportunity/opportunities:\n\n';
                    
                    for (Opportunity o : opps) {
                        String grade = o.Deal_Grade__c != null ? 
                                       o.Deal_Grade__c : 'Not scored';
                        String score = o.Deal_Score__c != null ? 
                                       String.valueOf(
                                       o.Deal_Score__c.intValue()) : '0';
                       
                        String amount = o.Amount != null ?
                                        String.valueOf(o.Amount) : '0';
                        String prob = o.Probability != null ?
                                      String.valueOf(o.Probability) : '0';
                        
                        resultText += '─────────────────────\n';
                        resultText += 'Name        : ' + o.Name + '\n';
                        resultText += 'Stage       : ' + o.StageName + '\n';
                        resultText += 'Amount      : ' + amount + '\n';
                        resultText += 'Close Date  : ' + 
                                       String.valueOf(o.CloseDate) + '\n';
                        resultText += 'Probability : ' + prob + '%\n';
                        resultText += 'Deal Score  : ' + score + '/100\n';
                        resultText += 'Deal Grade  : ' + grade + '\n';
                        
                        // Add recommendation
                        if (grade == 'A') {
                            resultText += 'Recommendation: HOT deal. ' +
                                          'Accelerate close now.\n';
                        } else if (grade == 'B') {
                            resultText += 'Recommendation: WARM deal. ' +
                                          'Follow up within 48 hours.\n';
                        } else if (grade == 'C') {
                            resultText += 'Recommendation: COLD deal. ' +
                                          'Re-qualify opportunity.\n';
                        }
                        resultText += '\n';
                    }
                    output.results = resultText;
                }
                
            } catch (Exception e) {
                output.found = false;
                output.recordCount = 0;
                output.results = 'Error searching opportunities: ' + 
                                  e.getMessage();
            }
            
            outputs.add(output);
        }
        return outputs;
    }
}