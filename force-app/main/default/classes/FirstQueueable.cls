public class FirstQueueable implements Queueable {
    public void execute(QueueableContext context) {
        System.debug('hello');

        // Chain the second Queueable job
        System.enqueueJob(new SecondQueueable());
    }
}