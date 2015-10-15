# Switch scalability test with idle Cbench switches

## Test description

This test is a subset of `sb_idle_scalability_mtcbench` and implemented within
`sb_idle_cbench.py` module. Further information is presented at
[sb_idle_scalability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_idle_scalability_mtcbench)


![](images/sample_results/switch_scalability_idle_cbench_switches/sb_idle_scalability_cbench.png)


## Usage

A switch scalability test with active Cbench switches can be started by
specifying the following options in NSTAT command line:

- `--test=sb_idle_scalability_cbench`
- `--sb-generator-base-dir=<Cbench dir>`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_sb_idle_scalability_cbench` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config` option to run
a sample test. For larger-scale stress tests, have a look at the corresponding
files under the `stress_test/stress_test_confs/` directory.

## Configuration keys

See the [configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches#configuration-keys)
page of southbound idle scalability tests with multithreaded Cbench.

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result keys

See the [result keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches#result-keys)
page of southbound idle scalability tests with multithreaded Cbench.

## Sample experimental results

The following figures show sample results from switch scalability stress tests
with the OpenDaylight controller operating in two modes:

- _RPC mode_: the controller is configured to directly reply to the switches
with a predefined Flow-Mod message at the OpenFlow plugin level (use of
`start_droptestRPC.sh` handler)
- _DataStore mode_: the controller additionally performs updates in its
DataStore (use of `start_droptestDS.sh` handlers)


![](images/images/sample_results/switch_scalability_idle_cbench_switches/throughput_lithium_RPC_sb_idle_scalability_cbench.png)


![](images/images/sample_results/switch_scalability_idle_cbench_switches/throughput_lithium_DS_sb_idle_scalability_cbench.png)





