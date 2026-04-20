# Docs:https://pawsey.atlassian.net/wiki/spaces/US/pages/edit-v2/286097469

# New session (auto-select node)
ssh volet@setonix-workflow.pawsey.org.au

# Reconnect to specific node
ssh volet@setonix-07.pawsey.org.au

# Screen
screen -S my_workflow_session

# Tmux
tmux new -s my_workflow_session

cd /path/to/workflow

# Nextflow
nextflow run your_workflow.nf

# Snakemake
snakemake --cores 1

# Detach
screen: Ctrl + A, then D
tmux:   Ctrl + B, then D

# Reattach
screen -r my_workflow_session
tmux attach -t my_workflow_session


module load nextflow/25.04.6
module load singularity/3.11.4-nompi
cd $MYSCRATCH
git clone --branch 1.0.0 https://github.com/nf-core/demo.git
cd demo/
nextflow run main.nf -profile test,pawsey_setonix --outdir nf

