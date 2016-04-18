# OpenDaylight Performance Stress Test Report v1.2: Berrylium vs Lithium SR3

## 1 Introduction

In this report we investigate several performance and scalability aspects of the
OpenDaylight Beryllium RC2 controller. The investigation targets the following
objectives:

- controller throughput
- switch scalability
- controller stability (sustained throughput)
- flow scalability and provisioning time

For our evaluation we have used [NSTAT](https://github.com/intracom-telecom-sdn/nstat) ,
an open source environment written in Python for easily writing SDN controller
stress tests and executing them in a fully automated and end-to-end manner.

For SouthBound (SB) traffic generation NSTAT uses both [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench)
and [Multinet](https://github.com/intracom-telecom-sdn/multinet).

*    MT-Cbench is a direct extension of the Cbench emulator which uses threading
to generate OpenFlow traffic from multiple streams in parallel. The motivation
behind this extension was to be able to boot-up and operate network topologies
with OpenDaylight much larger than those with the original Cbench, by gradually
adding switches in groups. We note here that, as in the original Cbench, the
MT-Cbench switches implement only a minimal subset of the OpenFlow 1.0 protocol,
and therefore the results presented here are expected to vary in real-world
deployments.

*    This gap is largely filled using [Multinet](https://github.com/intracom-telecom-sdn/multinet)
in NSTAT as an additional SB traffic generator, as it uses [OVS](http://openvswitch.org/) virtual switches
that accurately emulate the OpenFlow 1.3 protocol. NSTAT provides custom handling
logic for Multinet for better control over the lifecycle management of the
topology. Specifically, as with MT-Cbench, the main goal is to be able to
control the boot-up phase of switches by gradually adding them in groups.

For NorthBound (NB) traffic generation NSTAT uses custom scripts, originally
developed by the OpenDaylight community, for creating and writing flows to the
controller configuration data store.

## 2 NSTAT toolkit
The key components in NSTAT tests are
*    the SDN controller node,
*    the SB traffic generator node that emulates OpenFlow switches, and
*    optionally a NB node generating RESTCONF traffic towards the controller.
The NSTAT node lies at the heart of the environment and controls all others.
The general architecture is depicted in Figure 1. Every node is mapped on one or
more physical or virtual interconnected machines.

NSTAT is responsible for automating and sequencing every step of the testing
procedure, including building and deploying components on their corresponding
nodes, initiating and scaling SB and NB traffic, monitoring controller operation
in terms of correctness and performance, and producing performance reports along
with system and application health state and profiling statistics. Each of these
steps is highly configurable using a rich and simple JSON-based configuration
system.

![NSTAT flow](images/performance_report_1_3/NSTAT_architecture.png)

*__Figure 1__:NSTAT architecture*

Each stress test scenario features a rich set of parameters that determine the
interaction of the SB and NB components with the controller, and subsequently
trigger varying controller behavior. Such parameters are for example the number
of OpenFlow switches, the way they connect to the controller, the number of NB
application instances, the rate of NB/SB traffic and others, and in a sense they
define the “dimensions” of a stress test scenario.
One of NSTAT’s key features is that it allows the user to specify multiple
values for one or more such dimensions at the same time, and the tool itself
takes care to repeat the test over all their combinations in a single session.
This kind of exhaustive exploration of the multi-dimensional experimental space
offers a comprehensive overview of the controller’s behavior on a wide range of
conditions, making it possible to easily discover scaling trends, performance
bounds and pathological cases.

## 3 Experimental setup & configurations

The setup used in all experiments included in this report is summarized in the
following table:


| Host operating system        | Centos 7, kernel 3.10.0                         |
|:-----------------------------|:------------------------------------------------|
| Server platform              | Dell R720                                       |
| Processor model              | Intel Xeon CPU E5-2640 v2 @ 2.00GHz             |
| Total system CPUs            | 32                                              |
| CPUs configuration           | 2 sockets × 8 cores/socket × 2 HW-threads/core  |
| Main memory                  | 256 GB, 1.6 GHz RDIMM                           |
| Controller JVM Options       | -Xmx8G, -Xms8G, -XX:+UseG1GC, -XX:MaxPermSize=8G|
| OpenDaylight distribution    | [Beryllium RC2](https://nexus.opendaylight.org/content/repositories/autorelease-1058/org/opendaylight/integration/distribution-karaf/0.4.0-Beryllium-RC2/), [Lithium SR3](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.3-Lithium-SR3/distribution-karaf-0.3.3-Lithium-SR3.zip) |
| OpenDaylight configuration   | persistence = False, openflow plugin = "Helium design"|
| Multinet OVS version         |                   2.0.2                         |


## 4 Switch scalability stress tests

Switch scalability tests aim at exploring the maximum number of switches the
controller can sustain, when switches are being gradually added either in __idle__
or __active__ mode. Apart from the maximum number of switches the controller can
successfully see, a few more additional metrics are reported.

*   In __idle__ mode tests, NSTAT also reports the topology boot-up time for
different policies of connecting switches to the controller. From these results
we can deduce how to optimally boot-up a certain-sized topology and connect it
to the controller, so that the latter can successfully discover it at the
minimum time.

*   In __active__ mode tests, NSTAT also reports the controller throughput, i.e.
the rate at which the controller replies back to the switch-initiated messages.
Therefore, in this case, we also get an overview of how controller throughput
scales as the topology scales.

![](images/performance_report_1_3/switch_scalability_stress_test_with_active_MT_Cbench_switches.png)

*__Figure 2__: Switch scalability stress test with active MT-Cbench switches*

### 4.1 Active MT-Cbench switches

This is a switch scalability test with __switches in active mode__ emulated using
MT-Cbench. Its target is to explore the maximum number of switches the
controller can sustain while they consistently initiate traffic to it (active),
and how the controller servicing throughput scales as more switches are being
added. MT-Cbench switches send artificial OpenFlow 1.0 Packet-In messages to the
controller, which replies with also artificial OF1.0 Flow-Mod messages; these
message types dominate the traffic exchanged between the switches and the
controller.

#### 4.1.1  RPC mode
-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

![](images/performance_report_1_3/comparison_figures/sec_04_01_01_Fig_02.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_01_Fig_03.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_01_Fig_01.png)

*__Figure 3.1__: to be filled *


#### 4.1.2  DataStore mode

-  Controller: DataStore mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

![](images/performance_report_1_3/comparison_figures/sec_04_01_02_Fig_02.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_02_Fig_03.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_02_Fig_01.png)

*__Figure 4.1__: to be filled



### 4.2 Active Multinet switches

This is test is equivalent to __Active MT-Cbench Switches__ test, described in
section 4.1. The difference is that we trigger OpenFlow 1.3 Packet-In traffic,
from the topology switches, which leads to Flow-Mod messages from the
Controller to the topology switches. The topology is created with the use of
Multinet tool and the type of switches used are OVS. With this test
we emulate a more realistic testing scenario, compared to the one we have with
MT-Cbench. The traffic statistics of the communication between the controller
and OVS switches are monitored with the use of
[oftraf](https://github.com/intracom-telecom-sdn/oftraf), OpenFlow traffic
monitor tool. With the use of oftraf we get the total throughput of
controller's outgoing traffic.

-  Controller: with l2switch plugin installed, configured to respond with
   mac-to-mac Flow-Mods to Packet-In messages with ARP payload
-  Multinet topology: (number of topology switches per worker node) [12, 25, 50, 100, 200, 300]
-  Number of worker nodes: 16
-  Group size: [1]
-  Group delay: [3000] msec
-  Topology type: [linear]
-  Hosts per switch: [2]
-  Traffic generation interval: 60000 msec
-  Packet-In transmission delay: 500 msec
-  OpenVSwitch version: 2.0.2

In this case switch topology size is equal to __[192, 400, 800, 1600, 4800]__

![](images/performance_report_1_3/comparison_figures/sec_04_02_Fig_01.png)
![](images/performance_report_1_3/comparison_figures/sec_04_02_Fig_02.png)
![](images/performance_report_1_3/comparison_figures/sec_04_02_Fig_03.png)

*__Figure 4.2__: to be filled

### 4.3 Idle MT-Cbench Switches

This is a switch scalability test with idle switches emulated using MT-Cbench.
As in the Multinet case, the goal is to explore the maximum number of idle
switches the controller can sustain, and how a certain-sized topology should be
optimally connected to it. In contrast to idle Multinet switches that exchange
ECHO, PacketINs with LLDP payload and MULTIPART messages with the controller,
MT-Cbench switches typically sit idle during main operation, without sending
or receiving any kind of messages. Due to this fact, the ability of the
controller to accept and maintain MT-Cbench switches is expected to be much
larger than the case of using realistic OpenFlow switches.

![](images/switch_scalability_stress_test_with_idle_mtcbench_switches.png)

*__Figure 8.__: Switch scalability stress test with idle MT-Cbench switches*


In order to push the controller performance to its limits, all test nodes
(controller, MT-Cbench) were executed on bare metal. To isolate the nodes from
each other, the CPU shares feature of NSTAT was used.

#### 4.3.1 RPC mode

-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,30,
40,50,60,70,80,90,100] threads, inter-thread creation delay [500,1000,2000,4000,
8000,16000] msec

![](images/performance_report_1_3/bootup_time_beryllium_RPC_sb_idle_scalability_mtcbench.png)

*__Figure 9.1__: Beryllium RC2, switch scalability with idle MT-Cbench switches*

![](images/performance_report_1_2/bootup_time_lithium_RPC_sb_idle_scalability_mtcbench.png)

*__Figure 9.2__: Lithium SR3, switch scalability with idle MT-Cbench switches*

### 4.4 Idle Multinet switches

This is a switch scalability test with idle switches emulated using Multinet. The
objective of this test is twofold:

*   first, to find the largest number of idle switches the controller can accept
and maintain.
*   Second, to find the combination of boot-up-related configuration keys that
leads to the fastest successful network boot-up.

Specifically, these keys are the group size at which switches are being
connected, and the delay between each group. We consider a boot-up as successful
when all network switches have become visible in the operational data store of
the controller. NSTAT reports the number of switches finally discovered by the
controller, and the discovery time.

![](images/performance_report_1_3/switch_scalability_stress_test_with_idle_Mininet_switches.png)

*__Figure 6__: Switch scalability stress test with idle Mininet switches*

During main test execution Multinet switches respond to ECHO and MULTIPART
messages sent by the controller at regular intervals. These types of messages
dominate the total traffic volume during execution.

The topology types currently supported are:

-  Disconnected
-  Linear
-  Mesh
-  Ring

For the Multinet based tests in this section we make use of Linear and
Disconnected topologies

In order to push the controller performance to its limits, the controller node
is executed on bare metal. Multinet is executed within a set of virtual machine,
see [master/worker functionality](https://github.com/intracom-telecom-sdn/multinet#features)
of Multinet.

#### 4.4.1 Disconnected and Linear topologies

-  Topology size: (number of topology switches per worker node) [100, 200, 300, 400, 500, 600]
-  Number of worker nodes: 16
-  Group size: [1, 5]
-  Group delay: [5000] msec
-  OpenVSwitch version: 2.0.2

In this case switch topology size is equal to __[1600, 3200, 4800, 6400, 8000, 9600]__

##### 4.4.1.1 Linear topology bootup time

![](images/performance_report_1_3/bootup_time_beryllium_sb_idle_scalability_multinet_LinearTopo.png)

*__Figure 6.1__: Beryllium RC2,Switch scalability with idle Multinet switches (linear topology)*

![](images/performance_report_1_2/bootup_time_lithium_sb_idle_scalability_multinet_LinearTopo.png)

*__Figure 6.2__: Switch scalability with idle Multinet switches (linear topology)*


##### 4.4.1.2 Disconnected topology bootup time

![](images/performance_report_1_3/bootup_time_beryllium_sb_idle_scalability_multinet_DisconnectedTopo.png)

*__Figure 7.1__: Switch scalability with idle Multinet switches (disconnected topology)*

![](images/performance_report_1_2/bootup_time_lithium_sb_idle_scalability_multinet_DisconnectedTopo.png)

*__Figure 7.2__: Switch scalability with idle Multinet switches (disconnected topology)*


### 4.5 Active Multinet switches

This is test is equivalent to __Active MT-Cbench Switches__ test, described in
section 4.1. The difference is that we trigger OpenFlow 1.3 Packet-In traffic,
from the topology switches, which leads to Flow-Mod messages from the
Controller to the topology switches. The topology is created with the use of
Multinet tool and the type of switches used are OVS. With this test
we emulate a more realistic testing scenario, compared to the one we have with
MT-Cbench. The traffic statistics of the communication between the controller
and OVS switches are monitored with the use of
[oftraf](https://github.com/intracom-telecom-sdn/oftraf), OpenFlow traffic
monitor tool. With the use of oftraf we get the total throughput of
controller's outgoing traffic.

-  Controller: with l2switch plugin installed, configured to respond with
   mac-to-mac Flow-Mods to Packet-In messages with ARP payload
-  Multinet topology: (number of topology switches per worker node) [12, 25, 50, 100, 200, 300]
-  Number of worker nodes: 16
-  Group size: [1]
-  Group delay: [3000] msec
-  Topology type: [linear]
-  Hosts per switch: [2]
-  Traffic generation interval: 60000 msec
-  Packet-In transmission delay: 500 msec

In this case switch topology size is equal to __[192, 400, 800, 1600, 4800]__

![](images/performance_report_1_3/comparison_figures/sec_04_02_Fig_01.png)
![](images/performance_report_1_3/comparison_figures/sec_04_02_Fig_02.png)
![](images/performance_report_1_3/comparison_figures/sec_04_02_Fig_03.png)

*__Figure 4.2__: to be filled


### 4.6 Idle MT-Cbench Switches

This is a switch scalability test with idle switches emulated using MT-Cbench.
As in the Multinet case, the goal is to explore the maximum number of idle
switches the controller can sustain, and how a certain-sized topology should be
optimally connected to it. In contrast to idle Multinet switches that exchange
ECHO, PacketINs with LLDP payload and MULTIPART messages with the controller,
MT-Cbench switches typically sit idle during main operation, without sending
or receiving any kind of messages. Due to this fact, the ability of the
controller to accept and maintain MT-Cbench switches is expected to be much
larger than the case of using realistic OpenFlow switches.

![](images/switch_scalability_stress_test_with_idle_mtcbench_switches.png)

*__Figure 8.__: Switch scalability stress test with idle MT-Cbench switches*


In order to push the controller performance to its limits, all test nodes
(controller, MT-Cbench) were executed on bare metal. To isolate the nodes from
each other, the CPU shares feature of NSTAT was used.

#### 4.6.1 RPC mode

-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,30,
40,50,60,70,80,90,100] threads, inter-thread creation delay [500,1000,2000,4000,
8000,16000] msec

![](images/performance_report_1_3/bootup_time_beryllium_RPC_sb_idle_scalability_mtcbench.png)

*__Figure 9.1__: Beryllium RC2, switch scalability with idle MT-Cbench switches*

![](images/performance_report_1_2/bootup_time_lithium_RPC_sb_idle_scalability_mtcbench.png)

*__Figure 9.2__: Lithium SR3, switch scalability with idle MT-Cbench switches*



### 4.7 Active MT-Cbench switches

This is a switch scalability test with __switches in active mode__ emulated using
MT-Cbench. Its target is to explore the maximum number of switches the
controller can sustain while they consistently initiate traffic to it (active),
and how the controller servicing throughput scales as more switches are being
added. MT-Cbench switches send artificial OpenFlow 1.0 Packet-In messages to the
controller, which replies with also artificial OF1.0 Flow-Mod messages; these
message types dominate the traffic exchanged between the switches and the
controller.

#### 4.7.1  RPC mode
-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

![](images/performance_report_1_3/comparison_figures/sec_04_01_01_Fig_02.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_01_Fig_03.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_01_Fig_01.png)

*__Figure 3.1__: to be filled *


#### 4.7.2  DataStore mode

-  Controller: DataStore mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

![](images/performance_report_1_3/comparison_figures/sec_04_01_02_Fig_02.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_02_Fig_03.png)
![](images/performance_report_1_3/comparison_figures/sec_04_01_02_Fig_01.png)

*__Figure 4.1__: to be filled


### 4.8 Conclusions

In active MT-Cbench switch scalability tests the throughput in “RPC mode” both
Lithium SR3 and Berylium RC2, have equivalent throughput performance. Also,
identical throughput performance, for the two controllers, we have for the
equivalent “DataStore mode” tests. In these tests the controllers can achieve
the same switch counts without problem, but at a significantly lower
throughput which scales linearly with the number of switches. This is expected
since the controller data store is being involved in this test case, which
adds to the critical path of the processing pipeline of a packet.

In case of active Multinet switch scalability test the traffic trend is the
same with the equivalent MT-Cbench tests, for both Beryllium RC2 and
Lithium SR3 controllers. Yet, comparing the output bytes diagrams of the two
controllers, we see that Lithium SR3 has RestCallsa much greater volume of bytes
transfere than Beryllium RC2. This must be a different implementation of the
installed features between the two controllers, which affects the verbosity
and size of the messages exchanged between the controller and OVS switches.
This leads to lower congestion and better utilisation of the communication
channel between the controller and switches.

In idle Multinet switch scalability tests we can see that Berylium RC2
controller has a significantly improved performance as it manages to handle
larger switch topologies than Lithium SR3. Berilium can successfully boot
Linear topologies of 6400 switches in groups of 1 - group delay 5000 msec and
4800 switches in groups of 5 - group delay 500 msec. For Disconnected
topologies Berylium RC2 manages to boot topologies of 8000 switches for both
combinations of group size and delay. For the common successful cases of both
controllers, Berylium RC2 does not have better bootup times. It just manages to
handle larger topologies with equivalent to Lithium SR3, bootup times.

In idle MT-Cbench switch scalability tests we can observe more clearly the
improved Berylium RC2 performance. The only failed cases are observed for group
delay (“cbench_thread_creation_delay_ms”) of 500 msec. All other cases are
successful while Lithium fails for bigger group delays than 500 msec. Again
the performance improvement is focused on the sizes of the topologies berilium
can handle and not the bootup times.


## 5 Stability stress tests

Stability tests explore how controller throughput behaves in a large time window
with a fixed topology connected to it. The goal is to detect performance
fluctuations over time.  The controller accepts a standard rate of incoming
traffic and its response throughput is being sampled periodically. NSTAT reports
these samples in a time series.

### 5.1 Idle Multinet switches

This tests are new and introduced for first time in NSTAT release 1.3. The
purpose of this test is to investigate the stability of controller to serve
standard traffic requirements of a large scale topology of idle switches.
There is always traffic to be served between the controller and the switches,
even when we do not have data to be transfered between hosts connected on
different switches of the topology. If the topology is large enough it causes
a signifficant overhead to the controller. With this test we try to find
limitations of the size of the topology that the controller can handle
with a steady performance through time.

#### 5.1.1 12 hours stress test

-   Topology size: (number of topology switches per worker node) 200
-   Number of worker nodes: 16
-   Group size: 1
-   Group delay: 2000 msec
-   Topology type: linear
-   Hosts per switch: 1
-   oftraf monitoring interval: 10000 msec
-   Monitor repeats: 4320
-   OpenVSwitch version: 2.0.2

In this case switch topology size is equal to __3200__

##### Outgoing packets per second

![](images/performance_report_1_3/comparison_figures/sec_05_02_01_Fig_01.png)

*__Figure 5.1__: to be filled *

##### outgoing bytes per second

![](images/performance_report_1_3/comparison_figures/sec_05_02_01_Fig_02.png)

### 5.2 Active MT-Cbench switches

In this series of experiments NSTAT uses a fixed topology of active MT-Cbench
switches to generate traffic. The switches send artificial OpenFlow 1.0 Packet-In
messages at a fixed rate to the controller, which replies with also artificial
OF1.0 Flow-Mod messages; these message types dominate the traffic exchanged
between the switches and the controller. We evaluate the controller both in
“RPC” and “DataStore” modes.

In order to push the controller performance to its limits, all test nodes
(controller, MT-Cbench) were executed on bare metal. To isolate the nodes from
each other, the CPU shares feature of NSTAT was used.

![](images/controller_stability_test_with_active_mtcbench_switches.png)
*__Figure 10__: Controller stability stress test with active MT-Cbench switches*

#### 5.2.1 DataStore mode, 12 hours running time

- Controller: DataStore mode
- MT-Cbench generator: Latency mode, 500 switches (50 switches per thread, 10
threads, 8 secs between thread creation)
-4320 internal generator repeats, 10 secs each (12h total running time)

![](images/performance_report_1_3/comparison_figures/sec_05_01_01_Fig_01.png)

*__Figure 5.1__: to be filled *


#### 5.2.2 RPC mode, 12 hours running time

-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 500 switches (50 switches per thread, 10
   threads, 8 secs between thread creation)
-  4320 internal generator repeats, 10 secs each (12h total running time)


![](images/performance_report_1_3/comparison_figures/sec_05_01_02_Fig_01.png)
![](images/performance_report_1_3/comparison_figures/sec_05_01_02_Fig_02.png)

*__Figure 5.1__: to be filled *

### 5.3 Conclusions

As we can see from the figures, Beryllium RC2 has signifficantly lower idle
traffic overhead, compared to Lithium SR3. Analysing the OpenFlow message
types, using oftraf monitoring tool we took the following distribution of
messages in an interval of 60 secs. Both controllers were configured to
request for statistics with a minimum interval of 5000 msec
(seting min-request-net-monitor-interval=5000 in file
<controller_base_dir>/etc/opendaylight/karaf/30-statistics-manager.xml).

|                    __Lithium SR3__                  |                    __Berilium RC2__               |
|-----------------------------------------------------|---------------------------------------------------|
|  * PacketOut:    [messages: 5037, bytes: 643848]    |  * PacketOut:    [messages: 5307, bytes: 678138]  |
|  * EchoRes:      [messages: 9135, bytes: 63945]     |  * EchoRes:      [messages: 8901, bytes: 62307]   |
|  * MultipartReq: [messages: 80040, bytes: 4265880]  |  * MultipartReq: [messages: 4797, bytes: 132531]  |

The increased idle traffic of Lithium SR3 is due to the increased [MultipartReq](http://flowgrammable.org/sdn/openflow/message-layer/statsrequest/#ofp_1_3)
messages. This causes an overhead to the communication channel between the
controller and switches.

## 6 Flow Scalability Stress Tests

With flow scalability stress tests we try to investigate both capacity and
timing aspects of flows installation via the controller NB (RESTCONF)
interface. In this test category we manage to activately engage both NB and SB
interfaces of the controller. To the NB interface we send requests for flow
operations that are finally applied, through the SB interface of the controller,
on a topology of switches. Specifically, the target metrics that
can be explored are:

- maximum rate of flows the controller can handle from the NB interface. For
  each request we send to the NB interface of the controller we wait to receive
  a successfull status code. We do this for all transmitted requests and we
  count the total time, untill all requests are transmitted and successfull
  status codes are received for all of them. Dividing this time with the total
  transmited flows, we get the transmission rate of requests, that
  the controller can handle.
- installation rate of flows end to end. With end-to-end we mean that the time is
  counted from the moment the first request is transmitted to the NB interface
  of the controller, untill we see all transmitted requests in the operational
  datastore of the controller. We divide this time with the number of total
  flow operations and we get the installation rate.

This test tries to emulate as closely as possible a situation where multiple NB
applications, that eachone controlls a subset of OpenFlow switches in a topology
connected to the SB interface of the controller, sends requests for flows
installations and deletions. Only one flow operation is sended per request.
To emulate the above situation we have created a NB flow generator that
creates flows in a scalable and configurable manner (number of flows,
delay between flow creation, number of worker threads). Multiple worker
threads (the number of these threads is configurable) are created and managed
from the NB generator. These threads emulate the different NB applications that
may send simultaneous requests. In order to controll the rate of these requests
we use a configurable delay between each request transmission from the worker
threads. Each worker controlls a subset of switches. Switches are distributed
evenly among workers and a worker may controll more than one switches. The
total number of requests is defined and destributed evenly among the worker
threads and the switches of the connected topology.

The flows are being written to the controller configuration data store via its
NB interface, and then forwarded to the underlying OpenFlow switch topology as
flow modifications. The test verifies that the specified number of flows have
been successfully installed on the switches by checking the controller's
operational data store.

![](images/flow_scalability_stress_test.png)

*__Figure 15__: Flow scalability stress test*

### 6.1 Test configuration setup

For both Lithium SR3 and Berylium RC2 we used the following setup

- Topology size: (number of topology switches per worker node) [1, 2, 4, 35, 70, 330]
- Number of worker nodes: 15
- Group size: [1]
- Group delay: [3000] msec
- Topology type: [linear]
- Hosts per switch: [1]
- Total flows to be added: [1000, 10000, 100000, 1000000]
- Flow creation delay: [0] msec
- Flow worker threads:  [5]
- Delete flows after addition: false
- OpenVSwitch version: 2.0.2

In this case switch topology size is equal to __[15, 30, 60, 525, 1050, 4950]__

### 6.2 Results

#### 6.2.1  Requests transmission rate for Flow additions (Flows/sec)

![](images/performance_report_1_3/add_controller_rate_lithium_nb_active_scalability_multinet.png)

*__Figure 16.1__: Lithium SR3, For each RestCall we wait to receive its status
code. In this rate we count only successful RestCalls (with status code 200).
This metric is equivalent to [Add Controller Time](https://www.opendaylight.org/sites/www.opendaylight.org/files/odl_wp_perftechreport_031516a.pdf#page=7)
of `OpenDaylight Performance: A Practical, Empirical Guide`.*


![NSTAT flow](images/performance_report_1_3/add_controller_rate_beryllium_nb_active_scalability_multinet.png)

*__Figure 16.1__: Berylium RC2, For each RestCall we wait to receive its status
code. In this rate we count only successful RestCalls (with status code 200).
This metric is equivalent to [Add Controller Time](https://www.opendaylight.org/sites/www.opendaylight.org/files/odl_wp_perftechreport_031516a.pdf#page=7)
of `OpenDaylight Performance: A Practical, Empirical Guide`.*

#### 6.2.2  End to end Flows installation rate (Flows/sec)

![](images/performance_report_1_3/flows_controller_installation_rate_lithium_nb_active_scalability_multinet.png)

*__Figure 16.1__: Lithium SR3, Flow installation time is measured from its
transmission on the NorthBound interface, until is stored in operational
DataStore*

![NSTAT flow](images/performance_report_1_3/flows_controller_installation_rate_beryllium_nb_active_scalability_multinet.png)

*__Figure 16.1__: Berylium RC2, Flow installation time is measured from its
transmission on the NorthBound interface, until is stored in operational
DataStore*



### 6.3 Conclusions

As we can see from the figures, Berylium RC2 has slightly lower performance in
the cases of small number of switches (cases from 15 to 60 switches), but
signifficantly better performance in large number of switches (it manages to
install 1000000 flows in cases of 525 and 1050 switches). Both controllers
achieve better performances as the number of switches raises up to the number
of 1050 and after that we see that their performance degrades. This happens
due to the threading model, controller implements in order to serve different
message types and priority queues it uses in order to give priorities to those
messages
(see [OpenDaylight OpenFlow Plugin:Backlog:Threading Model and Packet Handling Priority](https://wiki.opendaylight.org/view/OpenDaylight_OpenFlow_Plugin:Backlog:Threading_Model_and_Packet_Handling_Priority#Thread_Pools)
for more information).


## 7 Contributors
- [Nikos Anastopoulos](nanastop@intracom-telecom.com)
- [Panagiotis Georgiopoulos](panageo@intracom-telecom.com)
- [Konstantinos Papadopoulos](konpap@intracom-telecom.com)
