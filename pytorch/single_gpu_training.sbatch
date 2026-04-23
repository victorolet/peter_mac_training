#!/bin/bash --login
# https://pawsey.atlassian.net/wiki/spaces/US/pages/51931230/PyTorch
#SBATCH --job-name=pytorch_singleGPU
#SBATCH --partition=gpu
#SBATCH --nodes=1              #1 node in this example 
#SBATCH --gres=gpu:1          #1 GPUs (1 "allocation pack" in total for the job)
#SBATCH --time=00:05:00
##SBATCH --account=pawsey0012-gpu #IMPORTANT: use your own project and the -gpu suffix
#SBATCH --reservation=--reservation=PeterMacInstituteTraining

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
srun -N 1 -n 1 -c 8 --gres=gpu:1 rocm-smi --showhw

#----
#If the script requires additional python modules not present in the pytorch container provided,
# Then users need to install them in a virtual environment,
# and define the path with the variables below:
#export MYENV=chooseAName
#export VENV_PATH=$MYSOFTWARE/manual/software/pythonEnvironments/pytorchContainer-environments/${MYENV}

#----
#Definition of the python script containing the pytorch training case
PYTHON_SCRIPT_DIR=$MYSCRATCH/peter_mac/
PYTHON_SCRIPT="$PYTHON_SCRIPT_DIR/mnist.py"

#----
#Additional Settings needed when using Pytorch module:
export TMPDIR="/tmp/${USER}-${SLURM_JOB_ID}"
mkdir -p $TMPDIR

#----
#Additional Settings needed for this Pytorch script:
export OMP_NUM_THREADS=1    #Effective variable to control the number of CPU threads

#----
#Execution
#Note: srun needs the explicit indication full parameters for use of resources in the job step.
#      These are independent from the allocation parameters (which are not inherited by srun)
#      In this case, there is only 1 task and 1 GPU allocated.
#      So, no optimal binding parameters are needed.
#      Therefore, "--gpus-per-task" and "--gpu-bind" are not used.
#      "-c 8" is used to force allocation of a full CPU chiplet (and corresponding memory) to the job.
#      Then, the REAL number of threads for the code SHOULD be defined by
#      the environment variables above.
echo -e "\n\n#------------------------#"
echo "Code execution:"
#Launch distributed training through torchrun inside the container
#When no virtual environment is needed:
srun -l -u -N 1 -n 1 -c 8 --gres=gpu:1 python3 ${PYTHON_SCRIPT}

#When using a virtual environment to make use of additional python modules:
#srun -l -u -N 1 -n 1 -c 8 --gres=gpu:1 bash -c "source $VENV_PATH/bin/activate && python3 ${PYTHON_SCRIPT}"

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


