package dsmt.l05;

import java.util.concurrent.Callable;
import java.util.concurrent.atomic.AtomicInteger;



/**
 * This class implements a trivial task, which draws a random number
 * and returns it (as a "callable" task), or print it on the screen (as a "Runnable" task).
 *
 */
public class TrivialTask implements Runnable, Callable<String> {

    static final int TASKDELAY = 3000; //milliseconds; the max rand delay for a task
    static final int MAXNUM = 12;      // the rand number must be drawn in the interval [0, MAXNUM]
    java.util.Random myPRNG = new java.util.Random(); // a per-task pseudo-random number generator - thread-safe???
    //what follows, let us obtain a counter value to label each task created
    static final AtomicInteger taskCounter = new AtomicInteger(0);
    final int taskID = taskCounter.getAndIncrement();


    @Override
    public void run() {
        System.out.println( call() );
    }


    @Override
    public String call() {

        wasteTime(); //idle for a (random) time, to promote different interleavings

        int numberDrawn = myPRNG.nextInt(MAXNUM+1);

        return message(numberDrawn);
    }


    /**
     * Helper method to compose a one-line message describing thread and task of a number drawn.
     *
     * @param num Number (int) the info message for has to be composed for.
     * @return The info message, properly formatted, for the given number
     */
    private String message(int num){
        // the following string is used to identify the executing thread
        String myThreadID = Thread.currentThread().toString();

        //defined this way just for "stylish" output
        String msg = new String(new char[taskID]).replace("\0", "....");

        // basic info to be inserted in the returned message
        msg = msg+"Task " + Integer.toString(taskID) +
                " run by "+ myThreadID +
                " - # drawn: " + Integer.toString(num);  //toString is unnecessary here, as it would be implicitly called
        return msg;
    }

    /**
     * Helper method to make the executing thread wait for a random time.
     * Used to promote random interleaving of threads.
     */
    private void wasteTime(){
        try {
            Thread.sleep( 1000+myPRNG.nextInt(TASKDELAY) );
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt(); //set its own "interrupted" flag
        }
    }

}
