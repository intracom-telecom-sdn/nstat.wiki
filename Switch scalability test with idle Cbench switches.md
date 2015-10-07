# Switch scalability test with idle Cbench switches

## Test description

This test is a subset of `sb_idle_scalability_mtcbench` and implemented within
`sb_idle_cbench.py` module. Further information is presented at
[sb_idle_scalability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_idle_scalability_mtcbench)


![](images/sample_results/sb_idle_scalability_cbench/sb_idle_scalability_cbench.png)


## southbound_active_stalability_cbench functionality

See the [functionality](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mtcbench#sb_idle_scalability_mtcbench-functionality)
page of southbound idle scalability tests with multithreaded Cbench.

## Configuration keys

See the [configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mtcbench#configuration-keys)
page of southbound idle scalability tests with multithreaded Cbench.

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result keys

See the [result keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mtcbench#result-keys)
page of southbound idle scalability tests with multithreaded Cbench.

## Sample experimental results

Tests involving (and not) controller's datastore operation have been executed.

*  Datastore tests: operations on controller's datastore take place,
(use of `start_droptestDS.sh`) controller start handler.
*  RPC tests: operations on controller's datastore DO NOT take place,
(use of `start_droptestRPC.sh`) controller start handler.

Sample experimental results are shown below.

![](images/images/sample_results/sb_idle_scalability_cbench/throughput_lithium_DS_sb_idle_scalability_cbench.png)


![](images/images/sample_results/sb_idle_scalability_cbench/throughput_lithium_RPC_sb_idle_scalability_cbench.png)








