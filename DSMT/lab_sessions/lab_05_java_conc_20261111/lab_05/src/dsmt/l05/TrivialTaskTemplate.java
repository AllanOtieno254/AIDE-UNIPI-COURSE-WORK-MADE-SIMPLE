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
    java.util.Random myPRNG = new java.util.Random(); // a per-task pseudo-random number generator
    //what follows, let us obtain a counter value to label each task created
    static final AtomicInteger taskCounter = new AtomicInteger(0);
    final int taskID = taskCounter.getAndIncrement();


    @Override
    public void run() {
        // insert your code here
    }


    @Override
    public String call() {

        wasteTime(); //idle for a (random) time, to promote different interleavings

        // insert your code here

        return "insert here the string to be returned";
    }


    /**
     * Helper method to compose a one-line message describing thread and task corresponding to a number drawn.
     *
     * @param num Number (int) the rand int number drawn.
     * @return The info message, properly formatted, for the given number
     */
    private String message(int num){
        // this method should be used inside run/call to create a message to show,
        // informing on what it is going on in this task
        // insert the code to compose the message here;

        return "put here the message";
    }

    /**
     * Helper method to make the executing thread wait for a random time.
     * Used to promote random interleaving of threads.
     */
    private void wasteTime(){
        try {
            Thread.sleep(myPRNG.nextInt(TASKDELAY) );
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt(); //set its own "interrupted" flag
        }
    }

}
