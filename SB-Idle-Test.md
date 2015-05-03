# Southbound Idle Test

## Overview

The SB idle test boots a topology in idle mode and queries installed switches,
reporting discovered switches and discovery (installation) times.  The switches
connected to the controller are idle in the sense that they do not initiate any
OpenFlow traffic, but rather respond to messages sent by the controller (bootup
functions, handshakes, statistics, etc.).  

The goal of idle tests is to investigate the controller **idle switch
scalability**, i.e. the ability to sustain a switch topology for various
switch numbers.
Specifically, the objectives are: 
- to find the largest possible number of active connections a controller 
  can **accept** and **maintain**
- to find the combination of boot-up-related configuration keys that leads 
  to the **fastest successful network boot-up**. We consider a boot-up 
  as successful when all network switches have become visible to the
   controller.
 
Idle switch scalability scenarios can be implemented by specifying multiple 
values in at least one of the following [configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys): 
- `generator_threads` 
- `generator_switches_per_thread` 
- `generator_thread_creation_delay_ms`

These keys determine the parameters for **progressively** booting switches 
into an SDN network, allowing in this way to find the combination for 
optimally booting a topology of certain size.

To plot some performance metric, e.g. network boot-up time, as switches
scale, the `x_axis_key` in the `plot` object key could be set to
`generator_switches` [result key](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#idle-test-result-keys) and the `y_axis_key` to the
corresponding metric key (`bootup_time_secs`, in this case).  

To run a sample idle switch scalability test, set the following options
in `test_orchestrator.py`: 
- `--test="idle"`
- `--json-config=stress_test/sample_test_confs/sb_idle/scalability_cbench.json` to use Cbench or `scalability_mtcbench.json` to use MT-Cbench

These JSON files contain sample configurations for this family of tests.
For larger-scale stress tests, have a look at the corresponding files 
in the `stress_test/stress_test_confs` folder. 

In order to prevent switches from initiating traffic, a large value should
be provided to the `generator_delay_before_traffic_ms` configuration
key to prevent the generator threads from sending traffic between the 
discovery deadline has ended. 

Currently, the idle test supports only the OpenDaylight (Helium) controller, due
to the way the controller is being queried for installed switches (RESTCONF
API). In general, it has been used with OpenDaylight and Cbench/MT-Cbench. To
run with other controllers/generators, please have a look at the [code
design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design) page to see conventions assumed.

Note that both Cbench and MT-Cbench do not emulate realistic topologies,
since emulated switches behave as they were isolated from each other, 
ignoring any LLDP messages from the controller. In this sense, results 
may vary from more realistic scenarios where complex generators could 
be used to emulate topologies. 

## Execution flow 

The following pseudo-code is a high-level presentation of the idle test 
execution flow: 

```
try:
    if controller_rebuild:
        build_controller;

    if generator_rebuild:
        build_generator;

    start_controller;

    samples = []
    for (a,b,c) in cartesian_product(threads, 
                                     switches_per_thread, 
                                     thr_delay):
        gt = generator_thread(a,b,c);
        mt = monitor_thread();
        mt.start();
        gt.start(); 
        wait(mt, gt);
        samples.append(mt.results);
    
        if controller_restart:
            stop_controller;
            start_controller; 

finally:
    dump(samples); 
    stop_controller; 
    clean_controller;
    clean_generator;
``` 


In the above pseudo-code:
- `threads` is the `generator_threads` config key, the array with the 
  different numbers of threads
- `switches_per_thread` is the `generator_switches_per_thread` config key, 
  the array with the different numbers of switches per thread 
- `thr_delay` is the `generator_thread_creation_delay_ms` conf key, 
  the array with the different delay values between threads creation 

These keys act as the **dimensions** for the idle test, essentially
defining its experimental space. 

Extending the test dimensions to include additional configuration keys is
rather straightforward. For example, to include the `controller_cpu_shares`
key, we would have to: 
- convert its type in the JSON file from "number" to "array of numbers"
- extend the cartesian product in the above loop to include the key

At every test iteration a monitor thread is created to query the controller
data store for installed switches. At the beginning, the monitor thread  
sleeps for an amount of time equal to `threads * thr_delay`. This is the 
expected boot-up time for the whole network. Afterwards, the monitor thread 
starts polling the controller data-store for installed switches, for an 
interval ("deadline") of 20 seconds. 
- if the thread succeeds in finding the expected number of switches before
  the deadline has passed, it sends back to the main thread the actual 
  discovery time (`bootup_time_secs` result key) and the number of switches 
  found (`discovered_switches` result key)
- if the deadline is reached without having found the expected number 
  of switches, the monitor thread sends back a `-1.0` value for the 
  discovery time and the actual number of switches found 

The execution flow is also depicted in the following figure.

![Idle test execution](images/idle_test.png)

## Experimental Results

Results from various cases involving idle tests are given in 
the [scalability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/ODL-scalability-results#idle-test-results-cbench-vs-mt-cbench) section.
