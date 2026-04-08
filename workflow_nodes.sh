# Docs:https://pawsey.atlassian.net/wiki/spaces/US/pages/edit-v2/286097469

# New session (auto-select node)
ssh username@setonix-workflow.pawsey.org.au

# Reconnect to specific node
ssh username@setonix-07.pawsey.org.au

# Screen
module load screen/<version>
screen -S my_workflow_session

# Tmux
module load tmux/<version>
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


