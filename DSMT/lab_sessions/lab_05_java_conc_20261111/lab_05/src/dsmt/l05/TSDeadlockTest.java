package dsmt.l05;

import java.util.List;
import java.util.concurrent.BrokenBarrierException;
import java.util.concurrent.CyclicBarrier;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.stream.Stream;

import static java.util.stream.Collectors.toList; //to be able to call toList() instead of Collectors.toList()

/**
 * An exercise to observe a thread starvation deadlock, which possibly occurs with bounded-size thread pools.
 * Write a program with a number of tasks (NUMTASKS) to be executed via a thread pool of given size (say, POOLSIZE).
 * A Barrier object (of class CyclicBarrier) must be shared across the tasks, and initialized to the value NUMTASKS.
 * Each task performs the following actions:
 * i) prints out a message to inform about its start
 * ii) wait on the barriers
 * iii) prints out another message to inform about its completion.
 * It can be observed that, whenever POOLSIZE is not large enough to host all the NUMTASKS tasks, a deadlock occurs.
 */
public class TSDeadlockTest {
    static final int NUMTASKS = 5 ;
    static final int POOLSIZE = 7 ;

    private static final ExecutorService myExecutor = Executors.newFixedThreadPool(POOLSIZE);
    //tasks are kept in a private field - a List of IncTsc instances.
    //The list is filled up by using Java8 streams. Of course, other options are valid as well.
    private static final List<BarrTask> myTasks = Stream.generate(BarrTask::new)
            .limit(NUMTASKS)
            .collect(toList());

    public TSDeadlockTest() {
    }


    public static void main(String[] arg){
        for(Runnable t: myTasks)
            myExecutor.execute(t);

        myExecutor.shutdown();
    }


    /**
     * A static nested class to implement a task (a Runnable one).
     */
    private static class BarrTask implements Runnable{
        //a static barrier is shared across all the instances of this class
        private static final CyclicBarrier sharedBarrier = new CyclicBarrier(NUMTASKS);

        public BarrTask() {
        }

        @Override
        public void run() {

            //Message to inform about the task start
            String msg = "Task "+Thread.currentThread().getName()+": STARTED!";
            System.out.println(msg);

            try {
                sharedBarrier.await();
            } catch (InterruptedException e) {
                throw new RuntimeException(e);
            } catch (BrokenBarrierException e) {
                throw new RuntimeException(e);
            }
            finally{
                msg = "Task "+Thread.currentThread().getName()+": DONE!";
                System.out.println(msg);
            }
        }
    }

}
