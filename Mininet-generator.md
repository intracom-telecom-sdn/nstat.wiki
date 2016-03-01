** Generate PacketsIN events from switches to controller

- on controller VM
    - run the controller NSTAT handler. contains the learning2 switch openFlow plugin
        ./start.sh

-on mininet VM
    - Start a new single topology with support of Openflow 1.3 protocol with openVSwitsh and connect it to the controller
        sudo mn --topo single,3 --switch ovsk,protocols=OpenFlow13 --controller=remote,ip=192.168.64.16,port=6653
    - make a continuous ping from h1 to h2.The ping should be successful
        mininet> h1 ping h2

- open a second terminal and connect on mininet VM
    - get all flows of switch1 
        sudo ovs-ofctl dump-flows s1
    - Install an new flow with a very high priority, that matches on every incomming packet and sent it to the controller as PacketIN. after the installation the ping command will stop been successful because now all packages are forwarded to controller.
        sudo ovs-ofctl add-flow s1 priority=65000,actions=CONTROLLER:65535
    - Now every time that a ping is send it matches the above rule, we see that at n_packets n_bytes flow rules counters are increasing. these counters increase when an incomming packet to the switch, matches the specific rule. A match with this rule has as a result to send a PacketIN to the controller
        
        sudo ovs-ofctl dump-flows s1
        output:
        cookie=0x0, duration=58.368s, table=0, n_packets=65, n_bytes=4970, idle_age=0, priority=65000 actions=CONTROLLER:65535

- The above can be verified if we run oftraf on the controller VM. We must git clone <oftraf>, cd into the directory of oftraf and finally run oftraf. 
    - This is done by running the command inside the oftraf folder
        sudo python oftraf.py --rest-host '192.168.64.16' --rest-port 5555 --of-port 6653 --ifname 'eth1' --server

    - Then get openflow Statistics with the following command
        curl http://192.168.64.16:5555/get_of13_counts
    - or alternatively open wireshark on mininet or controller VM and capture thetraffic using the following filter
        tcp.port == 6653&&ip.dst == 192.168.64.16
        in order to minimize the amount of captured traffic, increase the statistics interval of the controller. This helps the situation as the overal amount of captured traffic decreases dramatically when increase the statistics interval. In the spike the value that was used was 100000




Deletes the added flow that makes the switch send all incomming traffic to controller: sudo ovs-ofctl --strict del-flows s1 "priority=65000"   

