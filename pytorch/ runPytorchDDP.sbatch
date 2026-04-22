#!/bin/bash --login
#https://pawsey.atlassian.net/wiki/spaces/US/pages/51931230/PyTorch
#SBATCH --job-name=pytorch_multiGPU
#SBATCH --partition=gpu-dev
##SBATCH --partition=gpu
#SBATCH --nodes=2              #2 nodes in this example 
#SBATCH --exclusive             #All resources of the node are exclusive to this job
#                                              #8 GPUs per node (16 "allocation packs" in total for the job)
#SBATCH --time=00:05:00
#SBATCH --account=pawsey0012-gpu #IMPORTANT: use your own project and the -gpu suffix

#----
#Loading Pytorch module from the default software stack:
module load pytorch/2.7.1-rocm6.3.3

echo -e "\n\n#------------------------#"
module list

#----
#Printing the status of the given allocation
echo -e "\n\n#------------------------#"
echo "Printing from scontrol:"
scontrol show job ${SLURM_JOBID}

#----
#Display rocm hardware information
echo -e "\n\n#------------------------#"
echo "Printing from roc-smi:"
srun -N 2 -n 2 --ntasks-per-node=1 -c 64 --gres=gpu:8 rocm-smi --showhw

#----
#If the script requires additional python modules not present in the pytorch container provided,
# Then users need to install them in a virtual environment,
# and define the path with the variables below:
#export MYENV=chooseAName
#export VENV_PATH=$MYSOFTWARE/manual/software/pythonEnvironments/pytorchContainer-environments/${MYENV}

#----
#Definition of the python script containing the pytorch training case
PYTHON_SCRIPT_DIR=$MYSCRATCH/peter_mac/
PYTHON_SCRIPT="$PYTHON_SCRIPT_DIR/torchrun_mnist_ddp.py"

#----
#Additional Settings needed when using Pytorch module:
export TMPDIR="/tmp/${USER}-${SLURM_JOB_ID}"
mkdir -p $TMPDIR

#----
#Additional Settings needed for this Pytorch script:
export MIOPEN_USER_DB_PATH="$TMPDIR/miopen"
export MIOPEN_CUSTOM_CACHE_DIR="$TMPDIR/miopen_cache"
mkdir -p $MIOPEN_USER_DB_PATH $MIOPEN_CUSTOM_CACHE_DIR
export OMP_NUM_THREADS=8.    #Effective variable to control the number of CPU threads
export RDZV_PORT=29500
export RDZV_HOST=$(hostname)

#----
#Execution
#Note: srun needs the explicit indication full parameters for use of resources in the job step.
#      These are independent from the allocation parameters (which are not inherited by srun)
#      In this case, each task needs access to all the 8 available GPUs in each node where it's running.
#      So, no optimal binding can be provided by the scheduler.
#      Therefore, "--gpus-per-task" and "--gpu-bind" are not used.
#      Then, optimal use of resources is now responsability of the code.
#      "-c 64" is used to give access to all CPU chiplets (and memory) to the 1 task in each node.
#      But the REAL number of threads for the code SHOULD be defined by the environment variables above
#      and the parameters given to torchrun.
echo -e "\n\n#------------------------#"
echo "Code execution:"
#Launch distributed training through torchrun inside the container
#When no virtual environment is needed:
srun -l -u -N 2 -n 2 -c 64 --ntasks-per-node=1 --gres=gpu:8 \
singularity exec ${SINGULARITY_CONTAINER} \
torchrun --nnodes=2 --nproc_per_node=8 --rdzv_id=${SLURM_JOB_ID} \
--rdzv_backend=c10d --rdzv_endpoint="${RDZV_HOST}:${RDZV_PORT}" \
${PYTHON_SCRIPT} -e 20 -b 128

#When using a virtual environment to make use of additional python modules:
#srun -l -u -N 2 -n 2 -c 64 --ntasks-per-node=1 --gres=gpu:8 \
# singularity exec ${SINGULARITY_CONTAINER} \
# bash -c "source $VENV_PATH/bin/activate && \
# torchrun --nnodes=2 --nproc_per_node=8 --rdzv_id=${SLURM_JOB_ID} \
# --rdzv_backend=c10d --rdzv_endpoint=\"${RDZV_HOST}:${RDZV_PORT}\" \
# ${PYTHON_SCRIPT} -e 20 -b 128"

#----
# Remove any potentially leftover /tmp directories from this job
rm -rf ${TMPDIR}

#----
#Printing information of finished job steps:
echo -e "\n\n#------------------------#"
echo "Printing information of finished jobs steps using sacct:"
sacct -j ${SLURM_JOBID} -o jobid%20,Start%20,elapsed%20

#----
#Done
echo -e "\n\n#------------------------#"
echo "Done"