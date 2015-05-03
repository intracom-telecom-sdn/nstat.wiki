# Southbound Active Test

## Overview

The SB active test implements scenarios where a booted switch topology sends
OpenFlow traffic to the controller to probe its performance. 
They can be used to investigate performance for the following cases:

* **Switch Scalability**: measures controller performance as the switch 
  topology scales, giving a hint on controller's upper bound. 
* **Stability**: explores how controller performance behaves in a large 
  time window for a fixed topology

Active tests have been used with OpenDaylight and Cbench/MT-Cbench. 
To run with other controllers/generators, please have a look at the 
[code design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design) page for conventions assumed. 

Note that both Cbench and MT-Cbench do not emulate realistic topologies,
since emulated switches behave as they were isolated from each other, 
ignoring any LLDP messages from the controller. In this sense, results 
may vary from more realistic scenarios where complex generators could 
be used to emulate topologies. 


### Switch Scalability

Switch scalability scenarios can be implemented by specifying multiple values 
in one of or both `generator_threads` and `generator_switches_per_thread` 
[configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys), which determine the total number of switches.
 
To plot some performance metric, like e.g. controller throughput, as switches
scale, the `x_axis_key` in the `plots` object could be set to the
`generator_switches` [result key](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#active-test-result-keys) and the `y_axis_key` to the
corresponding metric key (`throughput_responses_sec`, in this case).  

To run a sample active switch scalability test, set the following options
in `test_orchestrator.py`: 
- `--test="active"`
- `--json-config=stress_test/sample_test_confs/sb_active/scalability_cbench.json` to use Cbench or `scalability_mtcbench.json` to use MT-Cbench

These JSON files contain sample configurations for this family of tests.
For larger-scale stress tests, have a look at the corresponding files 
in the `stress_test/stress_test_confs` folder. 

### Stability

Stability scenarios can be implemented by specifying a large number for 
the `generator_internal_repeats` [configuration key](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys), which 
determines how many times NSTAT will sample controller performance during
test execution. Multiplied with `generator_ms_per_test` this parameter
yields the overall test execution time. By setting the `x_axis_key` of
the plots to some globally ascending [result key](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#active-test-result-keys) like `global_sample_id`
or `timestamp`, we can plots performance and other trends in time. 
The file `stress_test/sample_test_confs/sb_active/stability_mtcbench.json` 
includes a sample configuration for this family of tests. 

To run a sample active stability test, set the following options
in `test_orchestrator.py`: 
- `--test="active"`
- `--json-config=stress_test/sample_test_confs/sb_active/stability_mtcbench.json` to use MT-Cbench

This JSON file contains sample configurations for this family of tests.
For larger-scale stress tests, have a look at the corresponding file 
in the `stress_test/stress_test_confs` folder. 


## Execution flow 

The following pseudo-code is a high-level presentation of the active test 
execution flow: 

```
try:
    if controller_rebuild:
        build_controller;

    if generator_rebuild:
        build_generator;

    start_controller;

    samples = []
    for (a,b,c,d,e,f) in cartesian_product(threads, 
                                           switches_per_thread, 
                                           thr_delay, 
                                           init_delay, 
                                           hosts,  
                                           repeats):
        gt = generator_thread(a,b,c,d,e,f);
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
- `init_delay` is the `generator_delay_before_traffic_ms` config key, 
  the array with the different delay values before threads start traffic 
  transmission
- `hosts` is the `generator_simulated_hosts` config key, the array with 
  the different numbers of simulated hosts
- `repeats` is the `test_repeats` config key, the number that a 
  given test is repeated

These keys act as the **dimensions** for the active test, essentially
defining its experimental space. 

Extending the test dimensions to include additional configuration keys is
rather straightforward. For example, to include the `controller_cpu_shares`
key, we would have to: 
- convert its type in the JSON file from "number" to "array of numbers"
- extend the cartesian product in the above loop to include the key

At every test iteration, a monitor thread is created to observe generator
thread output. Whenever the generator thread reports some interesting output
(e.g. controller throughput) after each internal iteration, the monitor thread
records it and samples additional statistics. All this info makes up an
experiment **sample** and is appended to a global samples list. The execution
flow is also depicted in the following figure. 

![Active test execution](images/active_test.png)

The rationale behind having a separate monitor thread is to be able to make 
**accurate stability measurements**. When the generator is configured to run
multiple internal loops (`generator_internal_repeats` key) without being 
externally restarted, it emulates a network topology that never changes. On
the contrary, when it is being restarted externally, it emulates a 
scenario of continuous disconnections/reconnections of the whole network, 
which is not helpful for estimating stability. 
In the first case, the only way to sample performance and other statistics 
at every internal iteration without extending the generator code, 
is to have a background thread "eavesdrop" the generator, take samples on
behalf of it and communicate them to the main context. This is what NSTAT does.


## Experimental results

Results from various cases involving active tests are given in 
[scalability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/ODL-scalability-results) and [stability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/ODL-stability-results) sections.
