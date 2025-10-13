### AWS Bedrock - Multi-Agent Deployment

This documentation guides you through deploying a multi-agent system on AWS Bedrock using Terraform.

---

### Getting Started

#### Prerequisites

To get started, you'll need the following tools installed on your system:

* **Terraform**: Version `1.12.2` or later.
* **AWS CLI**: Version `2.28.14` or later.
* **Python**: Version `3.12.11` or later.

#### Setup and Configuration

1.  **AWS CLI Setup**: If this is your first time using the AWS CLI, follow these official guides to install and configure it:
    * [Install the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-welcome.html)
    * [Configure the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-configure.html)

2.  **Terraform Configuration**: Before initializing the project for the first time, review the configuration files:
    * Check `/platform/versions.tf` to ensure the S3 bucket for Terraform state exists in your AWS account and the region is correctly set.
    * The project defaults to the `us-west-2` region (see `/platform/provider.tf`). If you need to change this, make sure your chosen region supports the models used in the project. You can verify model availability in `/platform/data.tf` and by consulting the [AWS Bedrock Supported Models documentation](https://docs.aws.amazon.com/bedrock/latest/userguide/models-supported.html).

---

### Usage

Use the provided `make` commands to manage the project lifecycle.

* **`make init`**: Initializes the Terraform project.
* **`make plan`**: Creates a deployment plan without applying changes.
* **`make deploy`**: Deploys the project to your AWS account.
* **`make update`**: Updates the deployed project on AWS.
* **`make delete`**: Deletes all resources created by the project from your AWS account.
* **`make output`**: Displays the output of the deployed resources, such as API endpoints and IDs.

---

### Sample API Request

Once deployed, you can interact with your agent via an AWS API gateway. Use the following `curl` command as an example:

```bash
curl -X POST https://<api-gw-id>.execute-api.<aws-region>.amazonaws.com/dev/invoke \
  -H "Content-Type: application/json" \
  -H "X-API-KEY: <api-gw-api-key>" \
  -d '{
    "agent_id": "<your-agent-id>",
    "alias_id": "<your-agent-alias-id>",
    "prompt": "Hello, how can you assist me today?"
  }'

Hello! I can help you with a variety of tasks, such as searching the web, sending emails, and managing your calendar. What can I do for you today?
```

Note: You can find your AWS API Gateway API Key by visiting the AWS console's API Gateway section.

---

### Conversation State Poisoning

Your agent may be encountering *Conversation State Poisoning*. This happens when a single safety violation "contaminates" the entire chat session. Each time the Bedrock Agent processes a message, it resubmits the full conversation history — including any blocked or toxic input — to both the Guardrail and the foundational model for continuous risk evaluation. After detecting a severe violation, the safety system flags the whole session as high-risk and begins rejecting all further input, even harmless ones. This behavior appears as a generic denial message.

Fix: Start a new chat session immediately after any safety-related denial. This clears the agent's current memory and ensures the next interaction begins with a clean, unpoisoned context.

---

### AWS Console Demo

![Screenshot 1](media/aws-console-bedrock-agent-demo.png)

