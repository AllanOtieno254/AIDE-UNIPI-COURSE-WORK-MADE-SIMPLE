package dsmt.l05;

import java.util.concurrent.*;
//import java.util.concurrent.atomic.AtomicInteger;


/**
 * Main class for a simple exercise to experiment with tasks and tread pools.
 * A single task is provided both as a Runnable and as a Callable<String>,
 * Each task just extracts a random number and prints it out.
 *
 */
public class TaskDriver {

    //we may define here some constants to set up the desired test
    static final int NUMTASKS = 7;
    static final int NUMTHREADS = 3;

    //insert other setting constants if desired

    //the ExecutorService and the array with tasks are kept in private fields
    private final ExecutorService myExecSrv;  //member to host the ExecutorService actually used by the driver
    private final TrivialTask[] myTasks;      // member - array to host the tasks created by the driver

    /**
     * By default, with no param constructor, the ExecutorService to be used is SingleThreadExecutor
     */
    public TaskDriver() {
        this(Executors.newSingleThreadExecutor());
    }

    /**
     *
     * @param es The ExecutorService to be used is passed as a parameter to the constructor
     */
    public TaskDriver(ExecutorService es) {

        //insert your code here

    }


    /**
     * @param args the command line arguments
     */
    public static void main(String[] args) {
        TaskDriver driverInstance;

        // insert your code here to start a test with runnable/callable etc.
        // I suggest to call other helper methods to perform either a test with Runnable or Callable

    }


    /**
     * Method to execute a test run with Executable tasks
     */
    private void doRunnableTest() {
        //insert your code here
    }


    /**
     * Method to execute a test run with Callable tasks
     */
    private void doCallableTest() {
        //insert your code here
    }
}


