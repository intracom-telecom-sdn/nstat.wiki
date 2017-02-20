# NSTAT Installation

The complete NSTAT architecture is depicted in the Figure below.

![](images/installation_nstat_architecture.png)

In princple, NSTAT is a multinode application software consisting of the NSTAT
node itself, the SouthBound emulator node, the NorthBound emulator node and the
SDN Controller node. For creating the NSTAT testing environment, once can either
build all individual nodes following a step by step guide, or either refer to
the automated process as this described in the
[nstat-cperf](https://github.com/intracom-telecom-sdn/nstat-cperf)
repository.

## Node deployment.

![](images/nstat_architecture_containers.png)

### Essential tools

In order to deploy the required nodes of NSTAT the following tools are required
- [Docker](https://www.docker.com/). Instructions of how to install Docker on linux
  can be found [here](https://docs.docker.com/engine/installation/linux/)
- [Docker-Compose](https://docs.docker.com/compose/). Instructions about how to install
  Docker-Compose on linux can be found [here](https://docs.docker.com/compose/install/)

After installing the aforementioned tools, there are two deployment options:
- Deploy Docker images locally, using the provided Dockerfiles.
- Use the prebuild Docker images

#### Deploy Docker images locally

- Clone NSTAT repository

  ```bash
  git clone https://github.com/intracom-telecom-sdn/nstat.git
  ```

- `cd` into the `deploy/docker` and select if you want docker image with
  `proxy` or `no_proxy` settings.
- Inside the corresponded folder you will find a file with the name `Dockerfile`.
  From this path execute the command

  ```bash
  docker compose -t base_nstat_image .
  ```

  in order to create the base NSTAT image, which will be used to create the containers
  of each NSTAT node.

  In case you use the `proxy` `Dockerfile` before you run the command to build
  the Docker image, edit the `Dockerfile` to change the proxy settings according
  to your needs

  ```bash
  ENV http_proxy="http://<your_proxy>:<your_port>/"
  ENV https_proxy="http://<your_proxy>:<your_port>/"

  RUN echo 'Acquire::http::Proxy "http://<your_proxy>:<your_port>/";' | tee -a /etc/apt/apt.conf
  RUN echo 'Acquire::https::Proxy "http://<your_proxy>:<your_port>/";'| tee -a /etc/apt/apt.conf

  RUN echo "http_proxy=http://<your_proxy>:<your_port>/" | tee -a /etc/environment
  RUN echo "https_proxy=http://<your_proxy>:<your_port>/" | tee -a /etc/environment
  RUN echo "no_proxy=127.0.0.1,localhost,<ip_addresses_of_containers>" | tee -a /etc/environment
  RUN echo "HTTP_PROXY=http://<your_proxy>:<your_port>" | tee -a /etc/environment
  RUN echo "HTTPS_PROXY=http://<your_proxy>:<your_port>/" | tee -a /etc/environment
  RUN echo "NO_PROXY=127.0.0.1,localhost,<ip_addresses_of_containers>" | tee -a /etc/environment
  ```

  After the image has built you can verify its existence using the following command

  ```bash
  docker images
  ```

  the output of this command should look like the following sample

  | REPOSITORY       | TAG      | IMAGE ID        | CREATED         | SIZE           |
  |:-----------------|:---------|:----------------|:----------------|:---------------|
  | base_nstat_image | latest   | c2c3152907b5    | 4 minutes ago   | 275.1 MB       |

- Create on the same folder path the `docker-compose.yml`. Edit the file and
  paste the following content

  ```bash
  version: '2'

  services:
    nstat:
      image: base_nstat_image
      privileged: true
      container_name: nstat
      hostname: nstat-node
      networks:
        nstat_net:
          ipv4_address: 10.0.1.10

    controller:
      image: base_nstat_image
      privileged: true
      container_name: controller
      hostname: ctrl-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.11

    mtcbench:
      image: base_nstat_image
      privileged: true
      container_name: mtcbench
      hostname: mtcbench-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.12

    nbgen:
      image: base_nstat_image
      privileged: true
      container_name: nbgen
      hostname: nbgen-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.12

    mn01:
        image: base_nstat_image
        privileged: true
        container_name: mn-01
        hostname: mn01-node
        depends_on:
          - nstat
        networks:
          nstat_net:
            ipv4_address: 10.0.1.13

    mn02:
      image: base_nstat_image
      privileged: true
      container_name: mn-02
      hostname: mn02-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.14

  networks:
    nstat_net:
      driver: bridge
      ipam:
        driver: default
        config:
        - subnet: 10.0.1.0/24
          gateway: 10.0.1.1
  ```

- Run the command

  ```bash
  docker-compose up -d
  ```
  in order to start the containers and topologies described in the `docker-compse.yml`
  file

  Created containers can be verified using the command

  ```bash
  docker ps -a
  ```

  The output of this command should look like the following sample

  ```bash
  | CONTAINER ID     | IMAGE                            | COMMAND             | CREATED            | STATUS            | PORTS  | NAMES      |
  |:-----------------|:---------------------------------|:--------------------|:-------------------|:------------------|:-------|:-----------|
  | 4c05473bb7c8     | base_nstat_image                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | controller |
  | 72e4572878e2     | base_nstat_image                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | mn-01      |
  | 13d191e6ef75     | base_nstat_image                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | mn-02      |
  | 60db64735a26     | base_nstat_image                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | nstat      |
  | 2b7ca294d1b4     | base_nstat_image                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | nbgen      |
  | 72e4572878e2     | base_nstat_image                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | mtcbench   |
  ```

#### Use prebuild Docker images from Docker Hub

There are prebuild images that can be pulled directly from Docker Hub. In this
way we bypass the build steps of the image. You can see those images on the
corresponded [Docker Hub repository](https://hub.docker.com/u/intracom/)

In order to use those images to create the Docker containers for NSTAT nodes

- Create the `docker-compose.yml` files that describes the nodes and paste the
  following context

  ```bash
  version: '2'

  services:
    nstat:
      image: intracom/nstat:proxy
      privileged: true
      container_name: nstat
      hostname: nstat-node
      networks:
        nstat_net:
          ipv4_address: 10.0.1.10

    controller:
      image: intracom/nstat-sdn-controllers:proxy
      privileged: true
      container_name: controller
      hostname: ctrl-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.11

    mtcbench:
      image: intracom/mtcbench:proxy
      privileged: true
      container_name: mtcbench
      hostname: mtcbench-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.12

    nbgen:
      image: intracom/nstat-nb-generator:proxy
      privileged: true
      container_name: nbgen
      hostname: nbgen-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.12

    mn01:
        image: intracom/multinet:proxy
        privileged: true
        container_name: mn-01
        hostname: mn01-node
        depends_on:
          - nstat
        networks:
          nstat_net:
            ipv4_address: 10.0.1.13

    mn02:
      image: intracom/multinet:proxy
      privileged: true
      container_name: mn-02
      hostname: mn02-node
      depends_on:
        - nstat
      networks:
        nstat_net:
          ipv4_address: 10.0.1.14

  networks:
    nstat_net:
      driver: bridge
      ipam:
        driver: default
        config:
        - subnet: 10.0.1.0/24
          gateway: 10.0.1.1
  ```

  if you want to deploy the `no_proxy` node containers just remove the
  `:proxy` suffix from the `image:` sections in the above file context

- Run the command

  ```bash
  docker-compose up -d
  ```
  in order to start the containers and topologies described in the `docker-compse.yml`
  file. The images should be pulled automatically from Docker Hub.

  Created containers can be verified using the command

  ```bash
  docker ps -a
  ```

  The output of this command should look like the following sample

  ```bash
  | CONTAINER ID     | IMAGE                                | COMMAND             | CREATED            | STATUS            | PORTS  | NAMES      |
  |:-----------------|:-------------------------------------|:--------------------|:-------------------|:------------------|:-------|:-----------|
  | 4c05473bb7c8     | intracom/nstat-sdn-controllers:proxy | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | controller |
  | 72e4572878e2     | intracom/multinet:proxy              | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | mn-01      |
  | 13d191e6ef75     | intracom/multinet:proxy              | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | mn-02      |
  | 60db64735a26     | intracom/nstat:proxy                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | nstat      |
  | 2b7ca294d1b4     | intracom/nbgen:proxy                 | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | nbgen      |
  | 72e4572878e2     | intracom/mtcbench:proxy              | "/usr/sbin/sshd -D" | About a minute ago | Up About a minute | 22/tcp | mtcbench   |
  ```

### Required actions on the host side


### NSTAT node

  [1] NSTAT repository


### Controller node

  [2] NSTAT-SDN-Controllers repository

### NorthBound emulator node

  [2] NSTAT-NB-Generator repository

### SouthBound emulator node

  [2] Multinet

  [2] MTCbench
