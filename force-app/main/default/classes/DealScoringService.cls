public class DealScoringService {

    public class DealInput {
        @InvocableVariable(label='Stage' required=true)
        public String stage;

        @InvocableVariable(label='Amount' required=true)
        public Decimal amount;

        @InvocableVariable(label='Close Date' required=true)
        public Date closeDate;

        @InvocableVariable(label='Probability' required=true)
        public Decimal probability;

        @InvocableVariable(label='Opportunity Name' required=true)
        public String oppName;
    }

    public class DealOutput {
        @InvocableVariable(label='Deal Score')
        public Integer dealScore;

        @InvocableVariable(label='Deal Grade')
        public String dealGrade;

        @InvocableVariable(label='Opportunity ID')
        public String opportunityId;
    }

    @InvocableMethod(label='Create Opportunity with Deal Score'
                     description='Creates an Opportunity and calculates deal score')
    public static List<DealOutput> createAndScoreOpportunity(List<DealInput> inputs) {

        List<DealOutput> results = new List<DealOutput>();

        for (DealInput input : inputs) {
            Integer score = 0;
            List<String> breakdown = new List<String>();

            // Factor 1: Stage = Proposal → +30
            if (input.stage != null && input.stage.equalsIgnoreCase('Proposal/Price Quote')) {
                score += 30;
                breakdown.add('Stage is Proposal: +30 pts');
            }

            // Factor 2: Amount > 100,000 → +20
            if (input.amount != null && input.amount > 100000) {
                score += 20;
                breakdown.add('Amount > $100k: +20 pts');
            }

            // Factor 3: Close Date within 30 days → +20
            if (input.closeDate != null && input.closeDate <= Date.today().addDays(30)) {
                score += 20;
                breakdown.add('Close date within 30 days: +20 pts');
            }

            // Factor 4: Probability > 70% → +30
            if (input.probability != null && input.probability > 70) {
                score += 30;
                breakdown.add('Probability > 70%: +30 pts');
            }

            // Assign grade
            String grade;
            if (score >= 80) {
                grade = 'A';
            } else if (score >= 50) {
                grade = 'B';
            } else {
                grade = 'C';
            }

            // Create the Opportunity
            Opportunity opp = new Opportunity(
                Name        = input.oppName,
                StageName   = input.stage,
                Amount      = input.amount,
                CloseDate   = input.closeDate,
                Probability = input.probability,
                Deal_Score__c     = score,
                Deal_Grade__c     = grade
            );

            insert opp;

            DealOutput output = new DealOutput();
            output.dealScore      = score;
            output.dealGrade      = grade;
            output.opportunityId  = opp.Id;
            results.add(output);
        }

        return results;
    }
}