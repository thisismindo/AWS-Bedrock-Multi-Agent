TERRAFORM = terraform

init:
	$(TERRAFORM) -chdir=platform init

plan: init
	$(TERRAFORM) -chdir=platform plan -out=agentcore-tfplan

deploy || update: init
	$(TERRAFORM) -chdir=platform apply agentcore-tfplan

delete: init
	$(TERRAFORM) -chdir=platform destroy

refresh: init
	$(TERRAFORM) -chdir=platform refresh

show: init
	$(TERRAFORM) -chdir=platform show agentcore-tfplan

output:
	$(TERRAFORM) -chdir=platform output
