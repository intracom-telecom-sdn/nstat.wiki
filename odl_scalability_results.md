<style>
.markdown-body img {
    max-width: 800px;
    box-sizing: border-box;
    width: 100%;
    height: auto;
}
</style>

# OpenDaylight scalability tests results

In this section we present indicative results regarding the scalability 
of OpenDaylight controller, both in idle and active tests. In the 
first case we investigate the maximum size of switch topology
that can be connected to the controller. In the second case we investigate
how controller performance varies as topology scales.


## Idle test results (Cbench vs MT-Cbench)

- Configuration 1 (`stress_test/stress_test_confs/sb_idle/scalability_cbench.json`)
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight Helium SR3 ("RPC drop-test" mode)
    - Generator: **Cbench** ("Latency" mode)
    - Switches per thread: [50,100,200,400,800,1000,1500,2000,2500,3000,3500,4000,4500,5000]
    - Threads: 1
    - Thread creation delay: 0

![Boot up time with Cbench](images/bootup_time_cbench.png )

- Configuration 2 (`stress_test/stress_test_confs/sb_idle/scalability_mtcbench.json`)
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight Helium SR3 ("RPC drop-test" mode)
    - Generator: **MT-Cbench** ("Latency" mode)
    - Switches per thread: 50
    - Threads: [1,2,4,8,16,20,30,40,50,60,70,80,90,100]
    - Thread creation delay: [500,1000,2000,4000,8000,16000]
    - Generator mode: Latency

![Boot up time with MT-Cbench](images/bootup_time_mtcbench.png )

- Configuration 3 (`stress_test/stress_test_confs/sb_idle/scalability_mtcbench.json`)
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight Helium SR3 ("RPC drop-test" mode)
    - Generator: **MT-Cbench** ("Latency" mode)
    - Switches per thread: 50
    - Threads: [1 2,4,8,16,20,30,40,50,60,70,80,90,100,120,140,160,180,200,220,240,260,280,300]
    - Thread creation delay: [500,1000,2000,4000,8000,16000]
    - Generator mode: Latency

![Boot up time with MT-Cbench](images/bootup_largescale_idle_mt_cbench.png )

- Conclusions: 
    - with MT-Cbench we were able to successfully boot 
      5000 switches at ~400 seconds best time. We might be able 
      to boot switches beyond this number but we haven't tried this
      yet. 
    - with Cbench we were able to successfully boot up to 400 switches
      only


## Active test results (Cbench vs MT-Cbench, Helium vs Hydrogen)

- Configuration 1 (`stress_test/stress_test_confs/sb_active/scalability_cbench.json`)
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight **Helium SR3** ("RPC drop-test" mode)
    - Generator: **Cbench** ("Latency" mode)
    - Switches per thread: [50,100,200,400,800,1000,1500,2000,2500,3000,3500,4000,4500,5000]
    - Threads: 1
    - Thread creation delay: 0
    - External test repeats: 2

![Active scalability Cbench](images/throughput_active_scalability_cbench.png )


- Configuration 2 (`stress_test/stress_test_confs/sb_active/scalability_mtcbench.json`)
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight **Helium SR3** ("RPC drop-test" mode)
    - Generator: **MT-Cbench** ("Latency" mode)
    - Switches per thread: [50]
    - Threads: [1,2,4,8,16,20,30,40,50,60,70,80,90,100]
    - Thread creation delay: 15000
    - External test repeats: 2

![Active scalability MT-Cbench](images/throughput_active_scalability_mtcbench.png )


- Configuration 3 (`stress_test/stress_test_confs/sb_active/scalability_mtcbench.json`)
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight **Helium SR3** ("RPC drop-test" mode)
    - Generator: **MT-Cbench** ("Latency" mode)
    - Switches per thread: [50]
    - Threads: [1,2,4,8,16,20,30,40,50,60,70,80,90,100,120,140,160,180,200,220,240,260,280,300]
    - Thread creation delay: 15000
    - External test repeats: 2

![Active scalability MT-Cbench](images/throughput_largescale_active_mt_cbench.png )


- Configuration 4
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight **Hydrogen** ("RPC drop-test" mode)
    - Generator: **Cbench** ("Latency" mode)
    - Switches per thread: [50,100,200,400,800,1000,1500,2000,2500,3000,3500,4000,4500,5000]
    - Threads: 1
    - Thread creation delay: 0
    - External test repeats: 2

![Active scalability Cbench Hydrogen](images/throughput_active_scalability_cbench_hydrogen.png )


- Configuration 5 
    - 32-core server, 256GB RAM
    - Controller: OpenDaylight **Hydrogen** ("RPC drop-test" mode)
    - Generator: **MT-Cbench** ("Latency" mode)
    - Switches per thread: [50]
    - Threads: [1,2,4,8,16,20,30,40,50,60,70,80,90,100]
    - Thread creation delay: 15000
    - External test repeats: 2


![Active scalability MT-Cbench Hydrogen](images/throughput_active_scalability_mtcbench_hydrogen.png )


- Conclusions
    - Again, with MT-Cbench we were able to successfully get performance results
    for 5000 switches (without having tried for more), while with Cbench we got
    non-zero results for up to 400 switches.  
    - In Hydrogen, MT-Cbench managed to successful generate traffic with up to 
    5000 switches. However, performance was almost 0.5x compared to Helium.
