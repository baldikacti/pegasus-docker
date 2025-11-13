# Pegasus-wms Docker

This repository contains multiarch [Docker](https://www.docker.com/) containers for containerized execution of [Pegasus](https://pegasus.isi.edu/) workflows.

**pegasus_base.Dockerfile**: Container for local execution. Only contains [Pegasus](https://pegasus.isi.edu/) and [HTCondor](https://htcondor.org/). Can be used as base image to build on top.
**pegasus_slurm.Dockerfile**: Container for HPC's with [Slurm](https://slurm.schedmd.com/) scheduler.

# Usage

## Build the container

```bash
# For local execution
docker build -t <name>:<tag> -f pegasus_base.Dockerfile .
# For slurm execution
docker build -t <name>:<tag> -f pegasus_slurm.Dockerfile .
```

## Run a Pegasus workflow locally with Docker

```bash
docker run \
    --rm \
    <name>:<tag> \
    python3 myworkflow.py
```

## Run a Pegasus workflow on a Slurm cluster with Docker

For Slurm execution or other schedulers, appropriate directories such as `/run/munge` and `slurm.conf` file has be mounted into the container.

```bash
docker run \
    --rm \
    -v /run/munge:/run/munge \
    -v /var/run/munge:/var/run/munge \
    -v /etc/slurm:/etc/slurm \
    -v /var/spool/slurm/slurmd/conf-cache/slurm.conf:/var/spool/slurm/slurmd/conf-cache/slurm.conf \
    -v $TMP:/tmp \
    <name>:<tag> \
    python3 myworkflow.py
```

## Run a Pegasus workflow locally with Apptainer/Singularity

The main difference between Docker and Apptainer/Singularity execution is, Apptainer/Singularity requires additional mounts for HTCondor's log files.

```bash
mkdir -p ./condor_logs/{lock,run,log,spool}
apptainer/singularity run \
    -B condor_logs/lock:/var/lock/condor \
    -B condor_logs/run:/var/run/condor \
    -B condor_logs/log:/var/log/condor \
    -B condor_logs/spool:/var/spool/condor \
    <name>_<tag>.sif \
    python3 myworkflow.py
```

## Run a Pegasus workflow on a Slurm cluster with Apptainer/Singularity

For Slurm execution or other schedulers, appropriate directories such as `/run/munge` and `slurm.conf` file has be mounted into the container.

```bash
mkdir -p ./condor_logs/{lock,run,log,spool}
apptainer/singularity run \
    -B /run/munge \
    -B /var/run/munge \
    -B /etc/slurm \
    -B /var/spool/slurm/slurmd/conf-cache/slurm.conf \
    -B condor_logs/lock:/var/lock/condor \
    -B condor_logs/run:/var/run/condor \
    -B condor_logs/log:/var/log/condor \
    -B condor_logs/spool:/var/spool/condor \
    <name>_<tag>.sif \
    python3 myworkflow.py
```
