<style>
.markdown-body img {
    max-width: 800px;
    box-sizing: border-box;
    width: 100%;
    height: auto;
}
</style>

# Southbound idle scalability tests with Cbench

## Test description

This test is a subset of `sb_idle_scalability_mtcbench` and implemented within
`sb_idle_cbench.py` module. Further information is presented at
[sb_idle_scalability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_idle_scalability_mtcbench)

## Sample experimental results

Tests involving (and not) controller's datastore operation have been
implemented.
*  Datastore tests: operations on controller's datastore take place
*  RPC tests: operations on controller's datastore DO NOT take place

Sample experimental results are shown below.

Controller boot-up time for various switches: DataStore |
:------------------:|
![](images/images/sample_results/sb_idle_scalability_cbench/throughput_lithium_DS_sb_idle_scalability_cbench.png)    |


Southbound idle scalability tests with Cbench: RPC |
:------------------:|
![](images/images/sample_results/sb_idle_scalability_cbench/throughput_lithium_RPC_sb_idle_scalability_cbench.png)    |
