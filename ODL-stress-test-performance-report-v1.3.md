# OpenDaylight Performance Stress Test Report v1.3: Berrylium vs Boron

Download below, the latest NSTAT Performance Stress Tests Report in pdf form.

- [02/07/2017]: Performance Stress Tests Report v1.3: **"Beryllium Vs Boron"** ([pdf](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.3.pdf))

# Executive Summary

In this report we present comparative stress test results performed on
OpenDaylight Beryllium SR0 controller against OpenDaylight Boron SR0. For these
tests the NSTAT (Network Stress–Test Automation Toolkit) [ [1] ](https://github.com/intracom-telecom-sdn/nstat) testing platform
and its external testing components (Multinet [ [2] ](https://github.com/intracom-telecom-sdn/multinet) ,
OFTraf [ [3] ](https://github.com/intracom-telecom-sdn/oftraf), MT–Cbench [ [4] ](https://github.com/intracom-telecom-sdn/mtcbench),
nstat-nb-generator [ [5] ](https://github.com/intracom-telecom-sdn/nstat-nb-emulator)) have been used. The test cases presented in this report
are identical to those presented in our previous performance report v1.2, so the
interested reader is referred to [ [6] ](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.2.pdf) for comprehensive descriptions. As opposed
to v1.2, in this report all test components have been executed within Docker
containers [ [7] ](https://www.docker.com/whatdocker) instead of KVM instances.

# NSTAT Toolkit

The NSTAT toolkit follows a modular and distributed architecture. With the term
modular we mean that the core application works as an orchestrator that
coordinates the testing process. It controls the lifecycle of different testing
components and also the coordination and lifecycle management of the testing
subject, the OpenDaylight controller. With the term distributed, we mean that
each component, controlled by NSTAT, can either run on the same node or on
different nodes, which can be either physical or virtual machines. In the latest
implementation of NSTAT we introduced the use of Docker containers [ [7] ](https://www.docker.com/whatdocker).

With the use of containers1 we can isolate the separate components and their use
of resources. In older versions of NSTAT we were using CPU affinity
[ [10] ](https://www.opendaylight.org/sites/www.opendaylight.org/files/odl_wp_perftechreport_031516a.pdf) to
achieve this resource isolation. In Fig.1 NSTAT toolkit architecture is depicted

![](images/performance_report_1_3/fig_01_nstat_architecture.png)


The provisioning of docker containers along with their interconnection,
is achieved with the use of 1) the docker–compose provisioning tool and 2)
the pre–built docker images which are present at docker hub [ [8] ](https://hub.docker.com/u/intracom/). All containers
were running on the same physical server.

# Experimental setup

Details of the experimental setup are presented in Table 1.

![](images/performance_report_1_3/table_01.png)

# Switch scalability stress tests

In switch scalability tests we test controller towards different scales of
OpenFlow switches networks. In order to create these networks we use either
MT–Cbench [ [4] ](https://github.com/intracom-telecom-sdn/mtcbench) or Multinet
[ [2] ](https://github.com/intracom-telecom-sdn/multinet). MT–Cbench generates OpenFlow traffic emulating a
“fake” Open- Flow v1.0 switch topology. Multinet utilizes Mininet [ [10] ](http://mininet.org/) and
OpenVSwitch v2.3.0 [ [11] ](http://openvswitch.org/.” http://openvswitch.org/) to emulate distributed OpenFlow v1.3 switch topologies.

In our stress tests we have experimented with topology switches operating in two
modes, idle and active mode: switches in idle mode do not initiate any traffic
to the controller, but rather respond to messages sent by it. Switches in active
mode consistently initiate traffic to the controller, in the form of PACKET_IN
messages. In most stress tests, MT–Cbench and Multinet switches operate both in
__active__ and __idle__ modes.


For more details regarding the tests setup, the reade should refer to the
NSTAT: OpenDaylight Performance Stress Test Report v1.2, [ [6] ](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.2.pdf).


![](images/performance_report_1_3/fig_01_switch_scalability_test.png)

## Idle Multinet switches
### Test configuration

  - topology types: ”Linear”, ”Disconnected”
  - topology size per worker node: 100, 200, 300, 400, 500, 600
  - number of worker nodes: 16
  - group size: 1, 5
  - group delay: 5000ms
  - persistence: enabled

In this case, the total topology size is equal to 1600, 3200, 4800, 6400, 8000,
9600.

### Results

Results from this series of tests are presented in Fig.3(a), 3(b) for a ”Linear”
topology and Fig.4(a), 4(b) for a ”Disconnected” topology respectively.


![](images/performance_report_1_3/fig_03_switc_scala_idle_multinet.png)
![](images/performance_report_1_3/fig_04_switc_scala_idle_multinet_disco.png)


## Idle MT-Cbench switches
### Test configuration

  - controller: ”RPC” mode
  - generator: MT–Cbench, latency mode
  - number of MT–Cbench threads: 1, 2, 4, 8, 16, 20, 30, 40, 50, 60, 70 , 80,
  90, 100 threads.
  - topology size per MT–Cbench thread: 50 switches
  - group delay: 500, 1000, 2000, 4000, 8000, 16000.
  - persistence: enabled

In this case switch topology size is equal to: 50, 100, 200, 300, 400, 800,
1000, 1500 2000, 2500, 3000, 3500, 4000, 4500, 5000.

### Results

Results of this test are presented in Fig.5(a), 5(b), 6(a), 6(b).

![](images/performance_report_1_3/fig_05_switc_scala_idle_mtcbench.png)

![](images/performance_report_1_3/fig_06_switc_scala_idle_mtcbench.png)


## Active Multinet switches

![](images/performance_report_1_3/fig_07_switch_scalability_test.png)

### Test configuration

  - controller: with l2switch plugin installed, configured to respond with
  mac–to–mac FLOW_MODs to PACKET_IN messages with ARP payload [12](https://github.com/intracom-telecom-sdn/multinet#generate-packet_in-events-with-arp-payload)
  - topology size per worker node: 12, 25, 50, 100, 200, 300
  - number of worker nodes: 16
  - group size: 1
  - group delay: 3000ms
  - topology type: ”Linear”
  - hosts per switch: 2
  - traffic generation interval: 60000ms
  - PACKET_IN transmission delay: 500ms
  - persistence: disabled

Switch topology size scales as follows: 192, 400, 800, 1600, 3200, 4800.

### Results

Results of this test are presented in Fig.8.

![](images/performance_report_1_3/fig_08_switch_scalability_test_active_multinet.png)


## Active MT-Cbench switches

### Test configuration, "RPC" mode

  - controller: ”RPC” mode
  - generator: MT–Cbench, latency mode
  - number of MT–Cbench threads: 1, 2, 4, 8, 16, 20, 40, 60, 80, 100 threads,
  - topology size per MT–Cbench thread: 50 switches
  - group delay: 15s
  - traffic generation interval: 20s
  - persistence: enabled

In this case, the total topology size is equal to 50, 100, 200, 400,
800, 1000, 2000, 3000, 4000, 5000.

### Test configuration, "DataStore" mode

  - controller: ”DataStore” mode
  - generator: MT–Cbench, latency mode,
  - number of MT–Cbench threads: 1, 2, 4, 8, 16, 20, 40, 60, 80, 100 threads,
  - topology size per MT–Cbench thread: 50 switches
  - group delay: 15s
  - traffic generation interval: 20s
  - persistence: enabled

In this case, the total topology size is equal to 50, 100, 200, 300,
400, 800, 1000, 2000, 3000, 4000, 5000.

### Results

Results for test configurations defined in sections 3.4.1, 3.4.2 are presented
in Figs.9(a), 9(b) respectively.

![](images/performance_report_1_3/fig_09_switch_scalability_test_active_mtcbench.png)

# Stability tests

Stability tests explore how controller throughput behaves in a large time
window with a fixed topology connected to it, Fig.10(a), 10(b). The goal is to
detect performance fluctuations over time.

The controller accepts a standard rate of incoming traffic and its response
throughput is being sampled periodically. NSTAT reports these samples in a time
series.

![](images/performance_report_1_3/fig_10_switch_stability_test.png)


## Idle Multinet switches

The purpose of this test is to investigate the stability of the controller
to serve standard traffic requirements of a large scale Multinet topology of
idle switches.

During main test execution Multinet switches respond to ECHO and MULTIPART
messages sent by the controller at regular intervals. These types of messages
dominate the total traffic volume during execution.

NSTAT uses the oftraf [ [3] ](https://github.com/intracom-telecom-sdn/oftraf) to measure the outgoing traffic of the controller. The
metrics presented for this case are the OpenFlow packets and bytes collected by
NSTAT every second, Fig.15.

In order to push the controller performance to its limits, the
controller is executed on the bare metal and Multinet on a set
of interconnected virtual machines.

### Test configuration

*    topology size per worker node: 200
*    number of worker nodes: 16
*    group size: 1
*    group delay: 2000ms
*    topology type: "Linear"
*    hosts per switch: 1
*    period between samples: 10s
*    number of samples: 4320
*    persistence: enabled
*    total running time: 12h

In this case switch topology size is equal to 3200.

### Results

The results of this test are presented in Fig.15

![](images/performance_report_1_3/fig_15_12_hour_stability_multinet.png)


## Active MT–Cbench switches

### Test configuration, ”DataStore” mode

  - controller: ”DataStore” mode
  - generator: MT–Cbench, latency mode
  - number of MT-Cbench threads: 10
  - topology size per MT–Cbench thread: 50 switches
  - group delay: 8s
  - number of samples: 4320
  - period between samples: 10s
  - persistence: enabled
  - total running time: 12h

In this case, the total topology size is equal to 500 switches.


### Results
The results of this test are presented in Fig.11, 12.

![](images/performance_report_1_3/fig_11_controller_stability_mtcbench.png)

![](images/performance_report_1_3/fig_12_controller_stability_mtcbench.png)


### Test configuration, ”RPC” mode

  - controller: ”RPC” mode
  - generator: MT–Cbench, latency mode
  - number of MT–Cbench threads: 10
  - topology size per MT–Cbench thread: 50 switches
  - group delay: 8s
  - number of samples: 4320,
  - period between samples: 10s
  - persistence: enabled
  - total running time: 12h

In this case, the total topology size is equal to 500 switches.

### Results

The results of this test are presented in Fig.13, 14.

![](images/performance_report_1_3/fig_13_controller_stability_mtcbench.png)

![](images/performance_report_1_3/fig_14_controller_stability_mtcbench.png)

# Flow scalability tests

With flow scalability stress tests we try to investigate both capacity and
timing aspects of flows installation via the controller NB (RESTCONF) interface,
Fig.16.

![](images/performance_report_1_3/fig_16_flow_scalability_test.png)


This test uses the NorthBound flow generator [ [5] ](https://github.com/intracom-telecom-sdn/nstat-nb-emulator) to create flows in a scalable
and configurable manner (number of flows, delay between flows, number of flow
writer threads). The flows are being written to the controller configuration
data store via its NB interface, and then forwarded to an underlying Multinet
topology as flow modifications, where they are distributed into switches in a
balanced fashion.

The test verifies the success or failure of flow operations via the controller’s
operational data store. An experiment is considered successful when all flows
have been installed on switches and have been reflected in the operational data
store of the controller. If not all of them have become visible in the datastore
within a certain deadline after the last update, the experiment is considered
failed.

Intuitively, this test emulates a scenario where multiple NB applications, each
controlling a subset of the topology, send simultaneously flows to their
switches via the controller’s NB interface at a configurable rate.

The metrics measured in this test are:

  - __Add controller time__ (tadd): the time needed for all requests to be sent
  and their response to be received (as in [ [9] ](https://www.opendaylight.org/sites/www.opendaylight.org/files/odl_wp_perftechreport_031516a.pdf)).
  - __Add controller rate__ (radd): radd = N / tadd, where N the aggregate number of
  flows to be installed by worker threads.
  - __End–to–end installation time__ (te2e): the time from the first flow
  installation request until all flows have been installed and become visible in
  the operational data store.
  - __End-to-end installation rate__ (re2e): re2e = N / te2e

In this test, Multinet switches operate in idle mode, without initiating any
traffic apart from the MULTIPART and ECHO messages with which they reply to
controller’s requests at regular intervals.

## Test configuration
For both Lithium and Beryllium we used the following setup

*    topology size per worker node: <span>1, 2, 4, 35, 70, 330</span>.
*    number of worker nodes: 15
*    group size: 1
*    group delay: 3000ms
*    topology type: “Linear”
*    hosts per switch: 1
*    total flows to be added: 1K, 10K, 100K, 1M
*    flow creation delay: 0ms
*    flow worker threads: 5
*    persistence: disabled

In this case switch topology size is equal to: 15, 30, 60, 525, 1050,
4950.

## Results

### Add controller time/rate

The results of this test are presented in Figs.17, 18, 19.

![](images/performance_report_1_3/fig_17_flow_scala.png)

![](images/performance_report_1_3/fig_18_flow_scala.png)

![](images/performance_report_1_3/fig_19_flow_scala.png)

### End-to-end flows installation controller time/rate

The results of this experiment are presented in Figs.20, 21.

![](images/performance_report_1_3/fig_20_flow_scala.png)

![](images/performance_report_1_3/fig_21_flow_scala.png)

# Contributors

*   [Nikos Anastopoulos](mailto:nanastop@intracom-telecom.com)
*   [Panagiotis Georgiopoulos](mailto:panageo@intracom-telecom.com)
*   [Konstantinos Papadopoulos](mailto:konpap@intracom-telecom.com)
*   [Thomas Sounapoglou](mailto:soth@intracom-telecom.com)

# References

  [1] [NSTAT: Network Stress Test Automation Toolkit.](https://github.com/intracom-telecom-sdn/nstat)

  [2] [Multinet: Large–scale SDN emulator based on Mininet.](https://github.com/intracom-telecom-sdn/multinet)

  [3] [OFTraf: pcap–based, RESTful OpenFlow traffic monitor.](https://github.com/intracom-telecom-sdn/oftraf)

  [4] [MT–Cbench: A multithreaded version of the Cbench OpenFlow traffic generator](https://github.com/intracom-telecom-sdn/mtcbench)

  [5] [NSTAT: NorthBound Flow Generator.](https://github.com/intracom-telecom-sdn/nstat-nb-emulator)

  [6] [NSTAT: Performance Stress Tests Report v1.2: ”Beryllium Vs Lithium SR3.](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.2.pdf)

  [7] [Docker containers.](https://www.docker.com/whatdocker)

  [8] [Docker–hub Intracom–repository.](https://hub.docker.com/u/intracom/)

  [9] [OpenDaylight Performance: A practical, empirical guide. End–to–End Scenarios for Common Usage in Large Carrier, Enterprise, and Research Networks.](https://www.opendaylight.org/sites/www.opendaylight.org/files/odl_wp_perftechreport_031516a.pdf)

  [10] [Mininet. An instant virtual network on your Laptop.](http://mininet.org/)

  [11] [OpenVSwitch.](http://openvswitch.org/.” http://openvswitch.org/)

  [12] [Generate PACKET_IN events with ARP payload.](https://github.com/intracom-telecom-sdn/multinet#generate-packet_in-events-with-arp-payload)

