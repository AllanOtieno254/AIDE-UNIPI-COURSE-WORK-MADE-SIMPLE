package dsmt.lab_06;

import com.ericsson.otp.erlang.OtpErlangAtom;
import com.ericsson.otp.erlang.OtpErlangObject;
import com.ericsson.otp.erlang.OtpErlangPid;
import com.ericsson.otp.erlang.OtpErlangString;
import com.ericsson.otp.erlang.OtpErlangTuple;
import com.ericsson.otp.erlang.OtpMbox;
import com.ericsson.otp.erlang.OtpNode;
import java.io.IOException;


/**
 * Exercise 1
 *
 * The following class implements a server Java application to be accessed by Erlang clients.
 * It uses one single OtpNode (default name "hiserver@localhost"), with one single mailbox
 * (default name "himailbox", default cookie "hicookie").
 * The server body is implemented in the "loop" method.
 * The server can be stopped by Erlang clients by sending the message 'stop' (an atom).
 *
 * To test the server, in an Erlang shell type the following commands:
 * erl -sname client@localhost -setcookie "hicookie"
 *
 * >{himailbox, hiserver@localhost}!{self(),"Alice"}.
 * >flush(). # in the erl shell -> Shell got {<10900.1.0>,"Hi Alice from the Java node!"}
 * >{himailbox, hiserver@localhost}!stop. # to stop the Java server
 *
 */

public class JavaErlSayHiServer {
    private OtpNode node;
    private OtpMbox mbox;

    public JavaErlSayHiServer(String nodeName, String mboxName, String cookie) throws IOException {
        if (cookie == "") {
            node = new OtpNode(nodeName);
        } else {
            node = new OtpNode(nodeName, cookie);
        }
        mbox = node.createMbox(mboxName);
    }

    public static void main(String[] args) throws Exception {
        String nodeName = "hiserver@localhost";
        String mailboxName = "himailbox";
        String cookie = "hicookie";
        if (args.length != 0) {
            if (args.length != 3) {
                System.out.println("wrong number of arguments");
                System.out.println("expected: nodeName mailboxName cookie");
                return;
            }
            nodeName = args[0];
            mailboxName = args[1];
            cookie = args[3];
        }

        try {
            JavaErlSayHiServer thisServer = new JavaErlSayHiServer(nodeName, mailboxName, cookie);
            System.out.println("Node: " + thisServer.node.toString() + "Cookie: " + thisServer.node.cookie().toString() );
            System.out.println("Mailbox: " + thisServer.mbox.getName().toString() );
            thisServer.loop();
        } catch (Exception e) {
            System.out.println("ERROR!\n" + e);
            e.printStackTrace();
        }
    }

    //server loop
    private void loop() {
        while(true) {
            System.out.println("Waiting for a message...");
            try {
            
                // HEREAFTER, INSERT THE CODE FOR THE INDICATED OPERATIONS
            
                //blocking receive operation
                

                //inspect the message content and, 
                //if properly formatted and 
                //if the required info has been retrieved,
                //send back the reply
                //just in case, add the code to deal with an incoming "stop"
                
                
            } catch (Exception e) {
                System.out.println("ERROR!\n" + e);
                e.printStackTrace();
            }
        }
    }
}
