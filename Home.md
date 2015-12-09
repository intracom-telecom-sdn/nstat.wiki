Welcome to the nstat wiki!

## Overview

NSTAT is an environment written in Python for easily writing and running
SDN controller stress tests in a highly-configurable and modular manner.

Key features in brief:
- [Fully automated, end-to-end testing](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#work-flow) with exhaustive test cases
- Easy and rich [configuration system](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys)
- [Scalable traffic generation](https://github.com/intracom-telecom-sdn/nstat/wiki/MT-Cbench),
  able to emulate networks in the order of [thousands of switches](https://github.com/intracom-telecom-sdn/NSTAT/wiki/OpenDaylight-scalability-results-lithium)
- Unification of different stress tests, see below:
  * Switch scalability test with idle [MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches) switches,
  and [Mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-Mininet-switches))
  * Switch scalability test with idle [MT-Cbench]https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-Cbench-switches  switches
  * Controller stability tests with active [MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches) switches
  * [Flow scalability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Mininet-switches) with idle Mininet switches
- Comprehensive reporting and configurable plotting

For a detailed features list have a look at the [features](https://github.com/intracom-telecom-sdn/nstat/wiki/Features) page.

-----------------------------------------------------------

## Get started!

To get started right away and run some sample test cases, proceed to the
[installation](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation)
page.

-----------------------------------------------------------

## Read the docs

- [NSTAT testing procedure, command line options and configuration parameters](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT)
- documentation for tests
- [MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/MT-Cbench) traffic generator
- [code design, concepts and conventions](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design)
- [code structure](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#code-structure)
- [plotting methodology](https://github.com/intracom-telecom-sdn/nstat/wiki/Plotting)

-----------------------------------------------------------

## Browse performance results

- [6/29/2015]: Performance Stress Tests Report for **OpenDaylight Lithium Release**: [[pdf ]](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.0.pdf).
- [8/30/2015]: Performance Stress Tests Report for **OpenDaylight Lithium Release**: [[pdf ]](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.1.pdf).
- [12/19/2015]: Performance Stress Tests Report for **OpenDaylight Lithium Release**: [[pdf ]](https://raw.githubusercontent.com/wiki/intracom-telecom-sdn/nstat/files/ODL_performance_report_v1.2.pdf).
- Indicative experimental results from [switch  scalability](https://github.com/intracom-telecom-sdn/nstat/wiki/OpenDaylight-scalability-results-lithium)
and [stability](https://github.com/intracom-telecom-sdn/nstat/wiki/OpenDaylight-stability-results-lithium)
test cases with OpenDaylight controller are provided. The [CPU shares](https://github.com/intracom-telecom-sdn/nstat/wiki/Cpu-shares) page
shows the performance effect of allocating different CPU partitions to test
components.

-----------------------------------------------------------

## What's next?

Plans and ideas for next releases are provided in the [future releases](https://github.com/intracom-telecom-sdn/nstat/wiki/Future-releases) page.

-----------------------------------------------------------

## Contact and Support

For issues regarding NSTAT, please use the [issue tracking](https://github.com/intracom-telecom-sdn/nstat/issues) section.

For any other questions and feedback, contact us at [nstat-support@intracom-telecom.com](mailto:nstat-support@intracom-telecom.com).



