### AWS Bedrock - Multi-Agent Deployment

This documentation guides you through deploying a multi-agent system on AWS Bedrock using Terraform.

---

### Architecture

```mermaid
flowchart TB
    subgraph Client
        User[User/Application]
    end

    subgraph AWS["AWS Cloud"]
        subgraph APILayer["API Layer"]
            APIGW[API Gateway<br/>POST /invoke]
            APIKey[API Key Auth]
            UsagePlan[Usage Plan<br/>Rate Limiting]
        end

        subgraph Compute["Compute Layer"]
            Lambda[Lambda Function<br/>InvokeBedrockAgent]
        end

        subgraph AI["Bedrock Multi-Agents"]
            Guardrail[Custom Guardrail<br/>PII, Profanity, Hate Speech]
            Agent1[Agent 1<br/>GPT-OSS 120B]
            Agent2[Agent 2<br/>Amazon Titan]
            Memory[(Session Memory<br/>7-day retention)]
        end

        subgraph Monitoring["Observability"]
            CWAlarms[CloudWatch Alarms<br/>Errors, Throttles, 5XX, 4XX]
        end

        subgraph Security["IAM"]
            LambdaRole[Lambda Execution Role]
            BedrockRole[Bedrock Agent Role]
        end
    end

    User -->|HTTPS + X-API-KEY| APIGW
    APIGW --> APIKey
    APIKey --> UsagePlan
    UsagePlan --> Lambda
    Lambda -->|InvokeAgent| Agent1
    Lambda -->|InvokeAgent| Agent2
    Agent1 --> Guardrail
    Agent2 --> Guardrail
    Agent1 <--> Memory
    Agent2 <--> Memory
    Lambda -.->|assumes| LambdaRole
    Agent1 -.->|assumes| BedrockRole
    Agent2 -.->|assumes| BedrockRole
    Lambda -.->|metrics| CWAlarms
    APIGW -.->|metrics| CWAlarms
```

#### Components

| Component | Description |
|-----------|-------------|
| **API Gateway** | REST API with API key authentication and usage plan throttling |
| **Lambda** | Invokes Bedrock agents and streams responses back to client |
| **Bedrock Agents** | Multi-agent pool (agent1, agent2) with configurable foundation models |
| **Guardrail** | Content filtering for PII, profanity, hate speech, and custom patterns |
| **Session Memory** | 7-day conversation retention using SESSION_SUMMARY |
| **CloudWatch** | Alarms for Lambda errors/throttles and API Gateway 4XX/5XX errors |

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

### Security Considerations

#### API Key Storage

By default, the API Gateway API key is output by Terraform and stored in the state file. For production deployments, consider these options:

* **AWS Secrets Manager**: Store the API key in Secrets Manager for rotation support and fine-grained access control.
* **AWS SSM Parameter Store**: A simpler, cost-effective option using SecureString parameters.
* **External Secrets Management**: Integrate with HashiCorp Vault or other secrets management solutions.

Ensure your Terraform state is stored securely (encrypted S3 bucket with restricted access) regardless of which approach you choose.

#### Rate Limiting

This project configures API Gateway usage plan throttling with the following defaults:

* **Burst Limit**: 5,000 requests (maximum concurrent requests)
* **Rate Limit**: 10,000 requests/second

These are the AWS account-level maximums for most regions. Adjust these values in `/platform/apigateway/apigateway.tf` based on your expected traffic and cost tolerance. For additional protection, consider:

* **AWS WAF**: Add rate-based rules for IP-level blocking.
* **Per-Method Throttling**: Configure throttling at the API method level for granular control.

Sources:
  - [https://docs.aws.amazon.com/apigateway/latest/developerguide/limits.html](https://docs.aws.amazon.com/apigateway/latest/developerguide/limits.html)
  - [https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-request-throttling.html](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-request-throttling.html)

---

### AWS Console Demo

![Screenshot 1](media/aws-console-bedrock-agent-demo.png)

