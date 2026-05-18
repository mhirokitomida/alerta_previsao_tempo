# AGENTS.md

## 1. Objective

Generate safe, reviewable, low-cost AWS infrastructure and Python code for a study/portfolio project using Terraform, Lambda, Kinesis, Firehose, S3, SNS, EventBridge, Secrets Manager, CloudWatch Logs and Jupyter notebooks.

Prioritize:

1. Security
2. Cost control
3. Least-privilege IAM
4. Reproducibility
5. Clear validation
6. Simple architecture
7. Manual human approval before provisioning or destroying AWS resources

Do not optimize for convenience at the expense of security, cost visibility or reviewability.

---

## 2. Project Architecture

This project builds a serverless weather ingestion and alerting pipeline using the Tomorrow.io API.

Expected flow:

```text
EventBridge Scheduler -> Lambda Producer -> Kinesis Data Streams

Kinesis Data Streams -> Firehose -> S3 raw JSON Lines
Kinesis Data Streams -> Lambda Alert Consumer -> SNS -> email alerts