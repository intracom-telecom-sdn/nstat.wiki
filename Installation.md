# NSTAT installation

## Native installation and execution on a Centos 7 system

To install NSTAT on a Centos 7 system and start executing some
sample tests, follow the steps below. The process should not be 
radically different for other Linux distributions.  

### Step 1 - Install required Centos packages

```bash
# Cbench build deps
$ yum install net-snmp net-snmp-devel libpcap-devel autoconf make automake \
      libtool libconfig-devel
      
# OpenDaylight build deps
$ yum install java-1.7.0-openjdk

# other deps
$ yum install git unzip wget net-tools
```

### Step 2 - Install `matplotlib`, `requests` and `psutil` python libraries

```bash
$ yum install python-devel python-matplotlib python-requests
$ wget https://bootstrap.pypa.io/get-pip.py
$ python get-pip.py
$ pip install psutil
```

### Step 3 - Clone NSTAT code

We assume that `$NSTAT_SRC` is the full path of the local directory where NSTAT
will be cloned.

```bash
$ git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

### Step 4 - Initialize `PYTHONPATH` environment variable

```bash
$ export PYTHONPATH=$NSTAT_SRC
```

### Step 5 - Run a sample stress test

```bash
$ cd $NSTAT_SRC
$ python ./stress_test/southbound/test_orchestrator.py \
	   --test="active" \
       --ctrl-base-dir=./ \
       --gen-base-dir=./ \
       --json-config=./stress_test/sample_test_confs/sb_active/scalability_cbench.json --json-output=results.json \
       --html-report=report.html \
       --output-dir=./out/
```

Note: you need to have write access to the `/opt` folder, where the controller build script downloads the ODL distribution zip if it does not already exist there 

For other test cases, set accordingly the `--test` and `--json-config` 
options to the values mentioned in [active](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Active-Test) and [idle test](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Idle-Test) pages.

### Step 6 - Inspect results

```bash
$ firefox ./out/report.html
```


## Docker-based installation and execution

### Step 1 - Install docker 

Refer to [Docker documentation](https://docs.docker.com/installation/)
for instructions on how to install Docker on your system.

### Step 2 - Setup local directories 

To run an end-to-end test with NSTAT you need to initialize the following 
environment variables, pointing to directories on your host machine that 
will be mounted to the Docker container:

- `$NSTAT_SRC`: will contain the NSTAT code
- `$NSTAT_SHARED`: shared between host and container; will be used to get 
   back results produced within the container
 
```bash 
$ export NSTAT_SRC=$HOME/nstat/
$ mkdir /tmp/nstat/
$ export NSTAT_SHARED=/tmp/nstat/
```

### Step 3 - Clone NSTAT code

```bash
$ git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

### Step 4 - Build the `nstat/base` Docker image

```bash
$ cd $NSTAT_SRC/docker/base
$ docker build -t nstat/base .
```

### Step 5 - Create Docker container to run NSTAT 

```bash
$ docker run -i -t \
    -v $NSTAT_SRC:/nstat_src/ \
    -v $NSTAT_SHARED:/nstat_shared/ \
    nstat/base \
    /bin/bash -c \
        'cp -r /nstat_src/ /nstat/; \
        export PYTHONPATH=/nstat/; \
        python /nstat/stress_test/southbound/test_orchestrator.py \
        --test="active" \
        --ctrl-base-dir=/nstat/ \
        --gen-base-dir=/nstat/ \
        --json-config=/nstat/stress_test/sample_test_confs/sb_active/scalability_mtcbench.json \
        --json-output=results.json --html-report=report.html \
        --output-dir=/nstat_shared/'
```

Note: if you cannot access the mounted directories `/nstat_src`,`/nstat`,
`/nstat_shared` inside the container with permission errors, try 
setting SELinux into permissive mode as follows:

```bash
$ su -c "setenforce 0"
```

### Step 6 - Inspect results

```bash
$ firefox $NSTAT_SHARED/report.html
```

