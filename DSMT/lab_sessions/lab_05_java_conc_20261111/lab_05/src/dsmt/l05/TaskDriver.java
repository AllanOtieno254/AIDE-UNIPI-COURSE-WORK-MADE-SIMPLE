package dsmt.l05;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.*;
//import java.util.concurrent.atomic.AtomicInteger;


/**
 * Main class for a simple exercise to experiment with tasks and tread pools.
 * A single task is provided both as a Runnable and as a Callable<String>,
 * Each task just extracts a random number and prints it out.
 *
 */
public class TaskDriver {

    //constants to set up the desired test
    static final int NUMTASKS = 7;
    static final boolean SERIALEXEC = false; //either serial execution or via thread pooling
    static final int NUMTHREADS = 3;
    static final boolean RUNNABLETEST = false; //either runnableTest or callableTest

    //the ExecutorService and the array with tasks are kept in private fields
    private final ExecutorService myExecSrv;
    private final TrivialTask[] myTasks;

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
        myExecSrv = es;
        // all the tasks are created and put in the array "myTasks"
        myTasks = new TrivialTask[NUMTASKS];
        for (int i = 0; i < myTasks.length; myTasks[i++] = new TrivialTask()) ;
    }


    /**
     * @param args the command line arguments
     */
    public static void main(String[] args) {
        TaskDriver driverInstance;

        if (SERIALEXEC)
            driverInstance = new TaskDriver();
        else
            driverInstance = new TaskDriver(Executors.newFixedThreadPool(NUMTHREADS));

        if (RUNNABLETEST)
            driverInstance.doRunnableTest();
        else
            driverInstance.doCallableTest();

    }


    /**
     * Method to execute a test run with Executable tasks
     */
    private void doRunnableTest() {
        for (Runnable t : myTasks)
            myExecSrv.execute(t);

        myExecSrv.shutdown();
    }


    /**
     * Method to execute a test run with Callable tasks
     */
    private void doCallableTest() {
        List<Future<String>> futureResults = new ArrayList<>();

        // submission of all the tasks, getting relative Futures in futureResults
        for (Callable<String> c : myTasks)
            futureResults.add(myExecSrv.submit(c));

        // collection of all the results out of Futures, and relative print
        for (Future<String> f : futureResults) {
            try {
                System.out.println(f.get());
            } catch (InterruptedException | ExecutionException ex) {
                System.out.println("Exception with one Future");
            }
        }

        myExecSrv.shutdown();
    }
}


