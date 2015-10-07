# Controller stability test with active Cbench switches

## Test description

This test is a subset of `sb_active_stability_mtcbench` and implemented within
`sb_active_cbench.py` module. Further information is presented at
[sb_active_stability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_active_stability_mtcbench)

![](images/sample_results/sb_active_stability_cbench/sb_active_stability_cbench.png)


## southbound_active_stalability_cbench functionality

See the [functionality](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches#sb_active_stability_mtcbench-functionality)
page of southbound active stability tests with multithreaded Cbench.

## Configuration keys

See the [configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches#configuration-keys)
page of southbound active stability tests with multithreaded Cbench.

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result keys

See the [result keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches#result-keys)
page of southbound active stability tests with multithreaded Cbench.

## Sample experimental results

Tests involving (and not) controller's datastore operation have been executed.

*  Datastore tests: operations on controller's datastore take place,
(use of `start_droptestDS.sh`) controller start handler.
*  RPC tests: operations on controller's datastore DO NOT take place,
(use of `start_droptestRPC.sh`) controller start handler.

Sample experimental results are shown below.

![](images/sample_results/sb_active_stability_cbench/throughput_lithium_DS_sb_active_stability_cbench.png)

![](images/sample_results/sb_active_stability_cbench/throughput_lithium_RPC_sb_active_stability_cbench.png)
