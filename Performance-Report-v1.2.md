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

For SouthBound (SB) traffic generation NSTAT uses both [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench)  and Mininet.

*    MT-Cbench is a direct extension of the Cbench  emulator which uses threading to
generate OpenFlow traffic from multiple streams in parallel. The motivation
behind this extension was to be able to boot-up and operate network topologies
with OpenDaylight much larger than those with the original Cbench, by gradually
adding switches in groups. We note here that, as in the original Cbench, the
MT-Cbench switches implement only a minimal subset of the OpenFlow 1.0 protocol,
and therefore the results presented here are expected to vary in real-world
deployments.

*    This gap is largely filled using [Mininet](http://mininet.org/) in NSTAT as
an additional SB traffic generator, as it uses OVS virtual switches that
accurately emulate the OpenFlow 1.3 protocol. NSTAT provides custom handling
logic for Mininet for better control over the lifecycle management of the
topology. Specifically, as with MT-Cbench, the main goal was to be able to
control the boot-up phase of switches by gradually adding them in groups.

For NorthBound (NB) traffic generation NSTAT uses custom scripts, originally
developed by the OpenDaylight community , for creating and writing flows to the
controller configuration data store.

## 2 NSTAT Toolkit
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
application instances, the rate of NB/SB traffic, and others, and in a sense
they define the “dimensions” of a stress test scenario. One of NSTAT’s key
features is that it allows the user to specify multiple values for one or more
such dimensions at the same time, and the tool itself takes care to repeat the
test over all their combinations in a single session. This kind of exhaustive
exploration of the multi-dimensional experimental space offers a comprehensive
overview of the controller’s behavior on a wide range of conditions, making it
possible to easily discover scaling trends, performance bounds and pathological
cases.

## 3 Experimental Setup & Configurations
The setup used in all experiments included in this report is summarized in the
following table:


| Host operating system    | Centos 7, kernel 3.10.0                         |
|:-------------------------|:------------------------------------------------|
| Server platform          | Dell R720                                       |
| Processor model          | Intel Xeon CPU E5-2640 v2 @ 2.00GHz             |
| Total system CPUs        | 32                                              |
| CPUs configuration       | 2 sockets × 8 cores/socket × 2 HW-threads/core  |
| Main memory              | 256 GB, 1.6 GHz RDIMM                           |
| Controller JVM Options   | -Xmx8G, -Xms8G, -XX:+UseG1GC, -XX:MaxPermSize=8G|
| OpenDaylight distribution| Beryllium RC2 [0.3.3-SNAPSHOT](https://nexus.opendaylight.org/content/repositories/autorelease-1058/org/opendaylight/integration/distribution-karaf/0.4.0-Beryllium-RC2/)|


## 4 Switch Scalability Stress Tests
Switch scalability tests aim at exploring the maximum number of switches the
controller can sustain, when switches are being gradually added either in __idle__
or __active__ mode. Apart from the maximum number of switches the controller can
successfully see, a few more additional metrics are reported.

*   In __idle__ mode tests, NSTAT also reports the topology boot-up time for different
policies of connecting switches to the controller. From these results we can
deduce how to optimally boot-up a certain-sized topology and connect it to the
controller, so that the latter can successfully discover it at the minimum time.

*   In __active__ mode tests, NSTAT also reports the controller throughput, i.e.
the rate at which the controller replies back to the switch-initiated messages.
Therefore, in this case, we also get an overview of how controller throughput
scales as the topology scales.

![](images/performance_report_1_3/switch_scalability_stress_test_with_active_MT_Cbench_switches.png)

*__Figure 2__: Switch scalability stress test with active MT-Cbench switches*

### 4.1 Active MT-Cbench Switches

This is a switch scalability test with switches in active mode emulated using
MT-Cbench. Its target is to explore the maximum number of switches the
controller can sustain while they consistently initiate traffic to it (active),
and how the controller servicing throughput scales as more switches are being
added. MT-Cbench switches send artificial OpenFlow 1.0 Packet-In messages to the
controller, which replies with also artificial OF1.0 Flow-Mod messages; these
message types dominate the traffic exchanged between the switches and the
controller.

#### 4.1.1  RPC Mode
-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec


![](images/performance_report_1_3/throughput_beryllium_RPC_sb_active_scalability_mtcbench.png)

*__Figure 3.1__: Beryllium RC2, switch scalability with active MT-Cbench switches (RPC mode)*

![](images/performance_report_1_2/throughput_lithium_RPC_sb_active_scalability_mtcbench.png)

*__Figure 3.2__: Lithium SR3, switch scalability with active MT-Cbench switches (RPC mode)*


#### 4.1.2 RPC mode, “Lithium-design” OpenFlow plugin

- Controller: RPC mode, “Lithium-design” OpenFlow plugin
- MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
- Test duration for each case: 20sec


*__Figure 4__: Switch scalability with active MT-Cbench switches (RPC mode, 'Lithium-design' OF plugin)*

#### 4.1.3  DataStore mode

-  Controller: DataStore mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

![](images/performance_report_1_3/throughput_beryllium_DS_sb_active_scalability_mtcbench.png)

*__Figure 5.1__: Beryllium RC2, Switch scalability with active MT-Cbench switches (RPC mode, 'Lithium-design' OF plugin)*

![](images/performance_report_1_2/throughput_lithium_DS_sb_active_scalability_mtcbench.png)

*__Figure 5.2__: Lithium SR3, Switch scalability with active MT-Cbench switches (RPC mode, 'Lithium-design' OF plugin)*

#### 4.1.4 DataStore mode, “Lithium-design” OpenFlow plugin

-  Controller: DataStore mode, “Lithium-design” OpenFlow plugin
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,40,
60,80,100] threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

*__Figure 6__: Switch scalability with active MT-Cbench switches (DataStore mode, 'Lithium-design' OF plugin)*

#### 4.1.5 Native vs virtualized execution

In this section we investigate the impact of virtualization on the performance
observed for the switch scalability test case with active MT-Cbench. Two
different scenarios are evaluated:

-  all components (controller, MT-Cbench, NSTAT) running directly on bare metal
-  all components running within a virtual machine

The configuration of the virtual machine was the following:

- Hypervisor: VirtualBox 5.0.10
- Guest OS: Ubuntu 14.04 LTS, kernel 3.13.0
- VM resources: 16 vCPUs, 32 GB RAM

On both scenarios, the same JVM parameters were used (-Xmx1024m, -Xms512m,
-XX:+UseG1GC, -XX:MaxPermSize=512m). Also, in native execution all components
were confined on 16 physical CPUs in order to have the same resources with the
virtualized scenario.

NSTAT configuration:

-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1, 2, 4, 8]
threads, 15sec inter-thread creation delay
-  Test duration for each case: 20sec

*__Figure 7__: Native execution*

*__Figure 8__: Virtualized execution*

As we can see, controller suffers a significant performance degradation in the
virtualized case. In an effort to bridge this performance discrepancy we
performed additional tests, assigning more vCPUs and memory to the VM, but
without notable improvements. As the virtualized execution involves all
components running within the same VM, without needing to perform any kind of
inter-VM communication, we speculate that this overhead could be attributed to
pure compute virtualization overheads.


In future releases of this report we intend to perform extensive experiments to
assess the impact of virtualization, by evaluating additional hypervisors,
different I/O virtualization technologies, and different containment options
(e.g. controller-only virtualization, generator-only virtualization, etc.). The
value of this investigation will be twofold: first, we will better understand
the sensitivities of each test scenario with respect to virtualization
overheads, and second, we will have a comprehensive comparison of different
virtualization technologies and options as regards performance.


### 4.2 Idle Multinet Switches

This is a switch scalability test with idle switches emulated using Mininet. The
objectives of this test are: first, to find the largest number of idle switches
the controller can accept and maintain. Second, to find the combination of
boot-up-related configuration keys that leads to the fastest successful network
boot-up. Specifically, these keys are the group size at which switches are being
connected, and the delay between each group. We consider a boot-up as successful
when all network switches have become visible in the operational data store of
the controller. NSTAT reports the number of switches finally discovered by the
controller, and the discovery time.

![](images/performance_report_1_3/switch_scalability_stress_test_with_idle_Mininet_switches.png)

*__Figure 9__: Switch scalability stress test with idle Mininet switches*

During main test execution Mininet switches respond to ECHO and MULTIPART
messages sent by the controller at regular intervals. These types of messages
dominate the total traffic volume during execution.

Mininet switches are being manipulated via custom handling logic. The topology
types currently supported are:

-  Disconnected
-  Linear
-  Mesh

In order to push the controller performance to its limits, the controller node
was executed on bare metal. Mininet was executed within a virtual machine.

#### 4.2.1 Disconnected and Linear topologies

-  Topology size (number of topology switches per worker node) [100, 200, 300, 400, 500, 600]
-  Number of worker nodes: 10
-  Group size: [1, 5]
-  Group delay: [5000] msec

##### 4.2.1.1 Linear topology bootup time
![](images/performance_report_1_3/bootup_time_beryllium_sb_idle_scalability_multinet_LinearTopo.png)

*__Figure 10.1__: Beryllium RC2,Switch scalability with idle Mininet switches (disconnected topology)*

![](images/performance_report_1_2/bootup_time_lithium_sb_idle_scalability_multinet_LinearTopo.png)

*__Figure 10.2__: Switch scalability with idle Mininet switches (linear topology)*

| Multinet Size      | Discovered switches  | Max Discovered switches | Time to discover switches (sec) | Successful bootup time (sec)|
|:-------------------|:---------------------|:------------------------|---------------------------------|-----------------------------|
| ``                 |                |                  |                                 |                             |


##### 4.2.1.2 Disconnected topology bootup time

![](images/performance_report_1_3/bootup_time_beryllium_sb_idle_scalability_multinet_DisconnectedTopo.png)

*__Figure 11.1__: Switch scalability with idle Mininet switches (disconnected topology)*

![](images/performance_report_1_2/bootup_time_lithium_sb_idle_scalability_multinet_LinearTopo.png)

*__Figure 11.2__: Switch scalability with idle Mininet switches (disconnected topology)*

#### 4.2.2 Mesh topology

-  Topology size (number of topology switches): [10 ,15, 20, 25]
-  Group size: [1]
-  Group delay: [100, 500] msec

*__Figure 12.1__: Switch scalability with idle Mininet switches (mesh topology)*

*__Figure 12.2__: Switch scalability with idle Mininet switches (mesh topology)*

### 4.3 Idle MT-Cbench Switches

This is a switch scalability test with idle switches emulated using MT-Cbench.
As in the Mininet case, the goal is to explore the maximum number of idle
switches the controller can sustain, and how a certain-sized topology should be
optimally connected to it. In contrast to idle Mininet switches that exchange
ECHO and MULTIPART messages with the controller, MT-Cbench switches typically
sit idle during main operation, without sending or receiving any kind of
messages. Due to this fact, the ability of the controller to accept and maintain
MT-Cbench switches is expected to be much larger than the case of using
realistic OpenFlow switches.


![](images/switch_scalability_stress_test_with_idle_mtcbench_switches.png)

*__Figure 13.__: Switch scalability stress test with idle MT-Cbench switches*


In order to push the controller performance to its limits, all test nodes
(controller, MT-Cbench) were executed on bare metal. To isolate the nodes from
each other, the CPU shares feature of NSTAT was used.

#### 4.3.1 RPC mode

-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 50 switches per thread, [1,2,4,8,16,20,30,
40,50,60,70,80,90,100] threads, inter-thread creation delay [500,1000,2000,4000,
8000,16000] msec


![](images/performance_report_1_3/bootup_time_beryllium_RPC_sb_idle_scalability_mtcbench.png)

*__Figure 14.1__: Beryllium RC2, switch scalability with idle MT-Cbench switches*

![](images/performance_report_1_2/bootup_time_lithium_RPC_sb_idle_scalability_mtcbench.png)

*__Figure 14.2__: Lithium SR3, switch scalability with idle MT-Cbench switches*



### 4.4 Conclusions

In active MT-Cbench switch scalability tests the throughput in “RPC mode” is
saturated at about 85K-90K responses/sec for switch counts larger than 500. The
same trend is ob-served with the “Lithium-design” OF plugin as well, but now the
throughput sees a notable improvement, ranging between 100K-120K responses/sec.
In “DataStore mode” tests the controller can achieve the same switch counts
without problem, but at a significantly lower throughput which scales linearly
with the number of switches. This is expected since the controller data store is
being involved in this test case, which adds to the critical path of the
processing pipeline of a packet. In contrast with the enhanced behavior observed
in “RPC mode”, the “Lithium-design” OF plugin in “DataStore mode” does not
exhibit better or scalable throughput, restricting it below 20 responses/sec for
every case.

In idle Mininet switch scalability tests the main differentiation is among the
Disconnected-Linear and Mesh topologies. In the first two topology types NSTAT
can successfully boot switches up to 200 without problems. The discovery times
vary significantly with the switch group size, yet the controller succeeds in
discovering all switches for every boot-up parameter. This implies that it could
perform even better, that is, with switches being added at a faster pace.
Booting larger topologies using Mininet was impractical. For this purpose, NSTAT
is currently in the process of integrating Multinet  as an effective alternative
for booting large scale Mininet topologies in a fast and resource efficient
manner. This will give us the opportunity to perform tests with switch counts in
the order of thousands. These results will be presented in a future release of
this report. In mesh topologies NSTAT was able to run scalability tests for much
lower switch counts. Indicatively, we present results for up to 25 switches. For
larger counts, booting the Mininet topology was impractical due to the
exponential link growth.

In idle MT-Cbench switch scalability tests we can observe more clearly the
impact of boot-up related parameters to switch scalability. Specifically, as the
delay between switch addition grows (“cbench_thread_creation_delay_ms”), the
controller is able to discover more switches, presumably because it is given
more time to perform the necessary registration actions in its data store. This
is a behavior we expect to see in idle Mininet tests in the future, using large
scale network emulation as we mentioned above. In any case, we stress once more
the value of these results: not only we can tell the absolute switch limit for a
certain case, but we can also derive the group size/group delay parameters that
will give the optimal boot-up time.


## 5 Stability Stress Tests

Stability tests explore how controller throughput behaves in a large time window
with a fixed topology connected to it. The goal is to detect performance
fluctuations over time.  The controller accepts a standard rate of incoming
traffic and its response throughput is being sampled periodically. NSTAT reports
these samples in a time series.

### 5.1 Active MT-Cbench Switches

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
*__Figure 15__: Controller stability stress test with active MT-Cbench switches*

#### 5.1.1 DataStore mode, 12 hours running time

- Controller: DataStore mode
- MT-Cbench generator: Latency mode, 500 switches (50 switches per thread, 10
threads, 8 seconds between thread creation)
-4320 internal generator repeats, 10 seconds each (12h total running time)

![](images/performance_report_1_3/throughput_beryllium_DS_sb_active_stability_mtcbench_no_restart_500Switches_12Hours.png)

*__Figure 16.1__: Beryllium RC2, controller stability stress test with active MT-Cbench switches (Datastore mode)*

![](images/performance_report_1_2/throughput_lithium_DS_sb_active_stability_mtcbench_no_restart_500Switches_12Hours.png)

*__Figure 16.2__: Lithium SR3, controller stability stress test with active MT-Cbench switches ((Datastore mode))*

#### 5.1.2 RPC mode, 12 hours running time

-  Controller: RPC mode
-  MT-Cbench generator: Latency mode, 500 switches (50 switches per thread, 10
   threads, 8 seconds between thread creation)
-  4320 internal generator repeats, 10 seconds each (12h total running time)

![](images/performance_report_1_3/throughput_beryllium_RPC_sb_active_stability_mtcbench_no_restart_500Switches_12Hours.png)

*__Figure 17.1__: Beryllium RC2, controller stability stress test with active MT-Cbench switches (RPC mode)*

![](images/performance_report_1_2/throughput_lithium_RPC_sb_active_stability_mtcbench_no_restart_500Switches_12Hours.png)

*__Figure 17.2__: Lithium SR3, controller stability stress test with active MT-Cbench switches (RPC mode)*

#### 5.1.3 RPC mode, “Lithium-design” OpenFlow plugin, 12 hours running time

-  Controller: RPC mode, “Lithium-design” OpenFlow plugin
-  MT-Cbench generator: Latency mode, 50 switches per thread, 10 threads, 8
   seconds between thread creation
-  4320 internal generator repeats, 10 seconds each (12h total running time)

*__Figure 18__: Beryllium RC2, controller stability stress test with active MT-Cbench switches (RPC mode, 'Lithium-design' OF plugin)*

### 5.2 Idle stability tests

This tests are new and introduced for first time in NSTAT release 1.3. The
purpose of this test is to investigate the stability of controller to serve
standard traffic requirements of a large scale topology of idle switches.
There is always traffic to be served between the controller and the switches,
even when we do not have data to be transfered between hosts connected on
different switches of the topology. If the topology is large enough it causes
a signifficant overhead to the controller. With this test we try to find
limitations of the size of the topology that the controller can handle
with a steady performance through time.

#### 5.2.1 Idle stability 12 hours stress test

-  Controller: Beryllium rc2
-  Multinet topology generator: 3200 switches on 16 worker nodes 200 switches
   per node, group size 1, 2000 milliseconds goup delay.
-  of_traf traffic monitoring tool, taking samples every 10000 miliseconds,
   4320 samples (12h total running time)
![](images/performance_report_1_3/outgoing_bytes_beryllium_sb_idle_stability_multinet.png)

*__Figure 17.19.1__: Beryllium RC2, controller stability stress test with idle Multinet switches*

![](images/performance_report_1_3/outgoing_bytes_lithium_sb_idle_stability_multinet.png)

*__Figure 17.19.2__: Lithium SR3, controller stability stress test with idle Multinet switches*

### 5.2 Conclusions

The OpenDaylight Lithium SR3 release exhibits in general stable sustained
throughput within a large 12-hour time window. This is a clear improvement over
previous releases (e.g. Helium), where controller response throughput was
steadily degrading, to finally reach zero values. The different performance
levels observed in each of the “DataStore mode” and “RPC mode/Lithium-design”
cases should be attributed probably to periodic external system loads. The
“Lithium-design” OF plugin implementation performs stably and with improved
throughput, as we have already seen in the switch scalability tests.

## 6 Flow Scalability Stress Tests

In flow scalability stress tests an increasing number of NB clients install
flows on the switches of an underlying OpenFlow switch topology. With this test
one can investigate both capacity and timing aspects of flows installation via
the controller NB (RESTCONF) interface. Specifically, the targets metrics that
can be explored are:

- maximum number of flows the controller can handle from the NB interface
- time required to install a certain number of flows (or alternatively, the flow installation throughput)

This test uses the NorthBound flow generator  to create flows in a scalable and
configurable manner (number of flows, delay between flow creation). To emulate
conditions of an ever increasing stressing towards the controller NB interface,
the generator issues flows concurrently from multiple worker threads, which
mimic real-world NB clients. The number of these workers is also configurable.

The flows are being written to the controller configuration data store via its
NB interface, and then forwarded to an underlying OpenFlow switch topology as
flow modifications. The test verifies that the specified number of flows have
been successfully installed on the switches by checking the controller's
operational data store.

![](images/flow_scalability_stress_test.png)

*__Figure 19__: Flow scalability stress test*

### 6.1 Idle Mininet Switches

This is a flow scalability test with flows being installed on an idle Mininet
topology. A varying number of NB clients send configuration traffic as described
in the previous section. The Mininet switches do not initiate any traffic, but
respond to ECHO and MULTIPART messages sent by the controller at regular
intervals. These types of messages dominate the total SB traffic volume during
execution. In order to push the controller performance to its limits, the
controller and NB generator nodes were executed on bare metal. Mininet was
executed within a virtual machine.

#### 6.1.1 10 switches

- Mininet topology: 10 switches, linear, 1 host per switch
- Total flows to be added: [1000,10000,100000]
- Flow creation delay: [0,5,10] msec
- Flow worker threads:  [1,10,20]

![](images/performance_report_1_3/addition_time_vs_flow_operation_delay_beryllium_nb_active_scalability_mininet_10sw.png)

*__Figure 20.1__: Beryllium RC2, Flow scalability stress test with idle Mininet switches (10 switches)*

![NSTAT flow](images/performance_report_1_2/addition_time_vs_flow_operation_delay_beryllium_nb_active_scalability_mininet_10sw.png)

*__Figure 20.2__: Lithium SR3, Flow scalability stress test with idle Mininet switches (10 switches)*


#### 6.1.2 10 switches, “Lithium-design” OpenFlow plugin

-  Controller: “Lithium-design” OpenFlow plugin
-  Mininet topology: 10 switches, linear, 1 host per switch
-  Total flows to be added: [1000,10000,100000]
-  Flow creation delay: [0,5,10] msec
-  Flow worker threads:  [1,10,20]

*__Figure 21.1__: Beryllium RC2, Flow scalability stress test with idle Mininet switches (10 switches, 'Lithium-design', OF plugin)*

*__Figure 21.2__: Lithium SR3, Flow scalability stress test with idle Mininet switches (10 switches, 'Lithium-design', OF plugin)*



#### 6.1.3 100 switches

![NSTAT flow](images/performance_report_1_3/addition_time_vs_flow_operation_delay_beryllium_nb_active_scalability_mininet_100sw.png)

*__Figure 22.1__: Beryllium RC2, Flow scalability stress test with idle Mininet switches (100 switches, 'Lithium-design', OF plugin)*

![NSTAT flow](images/performance_report_1_2/addition_time_vs_flow_operation_delay_lithium_nb_active_scalability_mininet_100sw.png)


*__Figure 22.2__: Lithium SR3, Flow scalability stress test with idle Mininet switches (100 switches, 'Lithium-design', OF plugin)*


### 6.2 Conclusions

A first conclusion is that the number of underlying switches clearly affects the
flows installation time. In general, the 10 switches topology requires much less
time for installation of the same number of flows as compared to the 100
switches topology, which can be even a half of the latter. This is explained by
the additional complexity introduced to the controller when it has to manage a
larger number of switches. In the future we will perform more detailed tests to
investigate how exactly flow installation time scales with the topology size. A
second observation is that with the “Lithium-design” OF plugin there were more
successful installations of 100K flows, which witnesses enhanced ability of the
new plugin implementation to forward flows to the switches more efficiently.

In both 10 and 100 switches cases the flow installation times generally scale
linearly with the number of flows. It does not seem to be a clear trend on how a
certain flow count can be optimally installed, yet a rule of thumb derived from
most cases is that few workers with small flow creation delay yield the best
installation times.


## 7 Contributors
- [Nikos Anastopoulos](nanastop@intracom-telecom.com)
- [Panagiotis Georgiopoulos](panageo@intracom-telecom.com)
- [Konstantinos Papadopoulos](konpap@intracom-telecom.com)
