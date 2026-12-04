public class SecondQueueable implements Queueable {
    public void execute(QueueableContext context) {
        System.debug('hii');
    }
}