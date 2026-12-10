package dsmt.l05;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * An exercise to observe a thread starvation deadlock, which possibly occurs with bounded-size thread pools.
 * Write a program with a number of tasks (NUMTASKS) to be executed via a thread pool of given size (say, POOLSIZE).
 * A Barrier object (of class CyclicBarrier) must be shared across the tasks, and initialized to the value NUMTASKS.
 * Each task performs the following actions:
 * i) prints out a message to inform about its start
 * ii) wait on the barrier
 * iii) prints out another message to inform about its completion.
 * It can be observed that, whenever POOLSIZE is not large enough to host all the NUMTASKS tasks, a deadlock occurs.
 */
public class TSDeadlockTest {
    static final int NUMTASKS = 7 ;
    static final int POOLSIZE = 7 ;

    private static final ExecutorService myExecutor = Executors.newFixedThreadPool(POOLSIZE);


    //add a field to host all the tasks

    public TSDeadlockTest() {
    }


    public static void main(String[] arg){

        //INSERT YOUR CODE HERE, to initialize the tasks and use the ExecutorService
    }


    /**
     * A static nested class to implement a task (a Runnable one).
     */
    private static class BarrTask implements Runnable{

        //insert here the code to describe the task body

    }

}
