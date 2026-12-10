package dsmt.lab_06;

import com.ericsson.otp.erlang.*;

import java.io.IOException;
import java.util.List;
import java.util.Random;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.Stream;

import static java.util.stream.Collectors.toList;


/**
 * Exercise 2 (see exercises_06.html).
 *
 * The following class implements a client application for the Erlang server registered as
 * "avg_server" in node "avg_node@localhost" (short name).
 * Within one single OtpNode multiple mailboxes are used, each handled in a separate task, which
 * in turn is executed by means of and ExecutorServer. A client task is defined by
 * the static internal class AvgClientTask.
 * The main class acts as a driver for controlling all the tasks.
 *
 * To test this client application, make sure to start in advance the Erlang server in the proper
 * Erlang node, using the names indicated above.
 * The Erlang module with the average server is provided in the working directory, so you can open
 * the teminal and type:
 *
 * erl -sname avg_node@localhost -setcookie "hicookie"
 *
 * >c(avg).
 * >avg:start_avgserver(avg_server).
 *
 * at the end, to stop the server:
 * >avg_server!stop.
 */
public class JavaErlAvgClient {
    private static final String serverNodeName = "avg_node@localhost"; //configuration parameter
    private static final String serverRegisteredName = "avg_server"; //configuration parameter
    private static final String clientNodeName = "avg_client_node@localhost"; //configuration parameter
    private static String clientcookie = "hicookie"; //configuration parameter
    private static OtpNode clientNode;  //initialized in constructor

    //some constants as parameters to characterize the client structure
    private static final int NUM_TASKS = 3; //configuration parameter
    private static final int POOL_SIZE = 2; //configuration parameter
    private static final ExecutorService myExecutor = Executors.newFixedThreadPool(POOL_SIZE);

    private final List<AvgClientTask> myTasks; //initialized in constructor


    //main method; the first arg is interpreted as the cookie
    public static void main(String[] args) throws Exception {
        if (args.length > 0) clientcookie = args[0];
        JavaErlAvgClient driver = new JavaErlAvgClient(clientcookie);

        driver.doTest();
    }

    //constructor
    public JavaErlAvgClient(String cookie) throws IOException {
        if (!cookie.equals("")) {
            clientNode = new OtpNode(clientNodeName, cookie);
        }
        else {
            clientNode = new OtpNode(clientNodeName);
        }

        //initialization of the client tasks, using Stream
        myTasks = Stream.generate( () -> {
            try {
                return new AvgClientTask();
            } catch (IOException e) {
                e.printStackTrace();
            }
            return null;
        })
                .limit(NUM_TASKS)
                .collect(toList());
    }

    //method to run a test
    private void doTest() {
        for (Runnable t : myTasks)
            myExecutor.execute(t);
        myExecutor.shutdown();
    }


    /**
     * A static nested class to implement a task acting as an independent Erlang client for avgserver
     * (a Runnable one).
     */
    private static class AvgClientTask implements Runnable {
        private static final int NUM_RUNS = 3; //configuration parameter
        private final OtpMbox mbox; //one mailbox per task
        private final Random rndGen = new Random();
        private static final AtomicInteger counter= new AtomicInteger(0); //shared counter
        private final int taskID;  //one ID per task

        //a task ID is obtained, and a personal mailbox is created
        public AvgClientTask() throws IOException {
            taskID = counter.getAndIncrement();
            mbox = clientNode.createMbox("default_mbox_"+ taskID);
            System.out.println("Created mailbox "+ mbox.getName());
        }

        @Override
        public void run() {
            int drawnNum;
            double curr_avg;

            for (int i = 0; i < NUM_RUNS; i++) {
                drawnNum = rndGen.nextInt(100); //a random int is generated, for the req body
                try {
                    //waiting for a while
                    Thread.sleep(rndGen.nextInt(1000));

                    //composing the request message
                    OtpErlangInt num = new OtpErlangInt(drawnNum);
                    OtpErlangRef outRef = clientNode.createRef();
                    OtpErlangTuple reqMsg = new OtpErlangTuple(new OtpErlangObject[]{this.mbox.self(), outRef, num});

                    //sending out the request
                    mbox.send(serverRegisteredName, serverNodeName, reqMsg);
                    System.out.println("Request sent by " + Thread.currentThread().toString() + " : " +
                            reqMsg.toString());

                    //blocking receive operation
                    OtpErlangObject msg = mbox.receive();
                    //getting the message content - Format for the message: {senderPID, RefMsgID, <content_int>}
                    if (msg instanceof OtpErlangTuple) {
                        OtpErlangTuple tup = (OtpErlangTuple) msg;
                        OtpErlangRef inRef = (OtpErlangRef) (tup.elementAt(0));
                        if (inRef.equals(outRef)) { //the incoming msg must be the response for the corresponding request!
                            curr_avg = ((OtpErlangDouble) (tup.elementAt(1))).doubleValue();
                            System.out.println("Response received on mailbox "+mbox.getName()+" : " + msg.toString() +
                                    "Content: " + curr_avg);
                        }
                        else
                            System.out.println("Wrong format for the incoming message");
                    }
                } catch (Exception e) {
                    System.out.println("ERROR!\n" + e);
                    e.printStackTrace();
                }
            }
        }
    }

}
