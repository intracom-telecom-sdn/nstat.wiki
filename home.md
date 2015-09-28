Welcome to the nstat wiki!

## Overview

NSTAT is an environment written in Python for easily writing and running
SDN controller stress tests in a highly-configurable and modular manner.

Key features in brief:
- [Fully automated, end-to-end testing](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#work-flow) with exhaustive test cases
- Easy and rich [configuration system](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys)
- [Scalable traffic generation](https://github.com/intracom-telecom-sdn/nstat/wiki/MT-Cbench),
  able to emulate networks in the order of [thousands of switches](https://github.com/intracom-telecom-sdn/NSTAT/wiki/odl_scalability_results_lithium)
- Unification of different stress tests, see below:)
  * [south bound-active-scalability-cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-scalability-cbench)
  * [south bound-active-scalability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-scalability-mtcbench)
  * [south bound-active-stability-cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-stability-cbench)
  * [south bound-active-stability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-stability-mtcbench)
  * [south bound-idle-scalability-cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-cbench)
  * [south bound-idle-scalability-mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mininet)
  * [south bound-idle-scalability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mtcbench)
  * [south bound-idle-scalability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Northbound-active-scalability-mininet)
- Comprehensive reporting and [configurable plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/Plotting)

For a detailed features listing have a look at the [features](https://github.com/intracom-telecom-sdn/nstat/wiki/Features-1-1) page.

-----------------------------------------------------------

## Get started!

To get started right away and run some sample test cases, proceed to the
[installation](https://github.com/intracom-telecom-sdn/NSTAT/wiki/Installation)
page.

-----------------------------------------------------------

## Read the docs

- [NSTAT testing procedure, command line options and configuration parameters](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT)
- documentation for
  * [south bound-active-scalability-cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-scalability-cbench)
  * [south bound-active-scalability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-scalability-mtcbench)
  * [south bound-active-stability-cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-stability-cbench)
  * [south bound-active-stability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-active-stability-mtcbench)
  * [south bound-idle-scalability-cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-cbench)
  * [south bound-idle-scalability-mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mininet)
  * [south bound-idle-scalability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mtcbench)
  * [south bound-idle-scalability-mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Northbound-active-scalability-mininet)
  tests
- [MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/MT-Cbench) traffic generator
- [code design, concepts and conventions](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design)
- [code structure](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#code-structure)
- [plotting methodology](https://github.com/intracom-telecom-sdn/nstat/wiki/Plotting)

-----------------------------------------------------------

## Browse performance results

We provide indicative experimental results from [switch scalability](https://github.com/intracom-telecom-sdn/nstat/wiki/odl-scalability-results)
and [stability](https://github.com/intracom-telecom-sdn/nstat/wiki/ODL-stability-results)
test cases with OpenDaylight controller. The [CPU shares](https://github.com/intracom-telecom-sdn/nstat/wiki/CPU-shares) page shows the performance effect of allocating different CPU partitions
to test components.

-----------------------------------------------------------

## What's next?

Plans and ideas for next releases are provided in the [future releases](https://github.com/intracom-telecom-sdn/nstat/wiki/Future-releases.md) page.

-----------------------------------------------------------

## Contact and Support

For issues regarding NSTAT, please use the [issue tracking](https://github.com/intracom-telecom-sdn/nstat/issues) section.

For any other questions and feedback, contact us at [nstat-support@intracom-telecom.com](mailto:nstat-support@intracom-telecom.com).



