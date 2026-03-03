# AWS CI/CD Pipeline with Blue/Green Deployments

A fully automated, AWS-native CI/CD pipeline that builds, tests, and deploys a Node.js API using zero-downtime blue/green deployments. Every push to `main` triggers the pipeline, no third-party CI/CD tools needed.

![Pipeline Architecture](./docs/pipeline-architecture.svg)

## What This Project Demonstrates

- **AWS-native CI/CD**: CodeCommit → CodeBuild → CodePipeline (no GitHub Actions, no Jenkins)
- **Zero-downtime deployments**: Blue/green via CodeDeploy with automatic ALB traffic shifting
- **Automated testing**: Bun test runner executes on every build before deployment
- **Approval gates**: Manual approval stage with SNS email notifications
- **Auto rollback**: Failed deployments automatically roll back to the previous version
- **Build optimization**: S3 caching for dependencies and Bun runtime

## Architecture

```
Git Push → CodeCommit → CodeBuild (Bun) → Manual Approval (SNS) → CodeDeploy Blue/Green
                              |                                           |
                         Run tests                              Clone ASG → Deploy to
                         Cache to S3                            green → Health check →
                                                                Shift ALB traffic →
                                                                Terminate blue
```

### Blue/Green Deployment Flow

![Blue/Green Architecture](./docs/bluegreen-architecture.svg)

During deployment, CodeDeploy:

1. **Clones** the current Auto Scaling Group (blue)
2. **Spins up** new EC2 instances in the replacement ASG (green)
3. **Deploys** the latest revision using lifecycle hook scripts
4. **Validates** health via the ALB health check (`/health` endpoint)
5. **Shifts traffic** from blue to green through the Application Load Balancer
6. **Terminates** the original blue instances after a 5-minute wait period

Users experience zero downtime throughout this process.

## Tech Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| Application | Node.js, Express | REST API with health check endpoints |
| Runtime | Bun | Fast dependency install, test runner, and JS runtime |
| Source | AWS CodeCommit | Git repository with CloudWatch Event trigger |
| Build | AWS CodeBuild | Runs tests, packages artifacts to S3 with caching |
| Orchestration | AWS CodePipeline | Chains source → build → approval → deploy stages |
| Deploy | AWS CodeDeploy | Blue/green deployment with appspec.yml lifecycle hooks |
| Load Balancing | Application Load Balancer | Routes traffic on port 80 to target group on port 3000 |
| Compute | EC2 Auto Scaling Group | t3.micro instances with CodeDeploy agent |
| Notifications | Amazon SNS | Email notifications for approval gate |
| Monitoring | Amazon CloudWatch | Event rules for pipeline triggers, build logs |
| Storage | Amazon S3 | Build artifacts and dependency cache |
| Security | IAM | Service roles for CodeBuild, CodeDeploy, CodePipeline, and EC2 |

## API Endpoints

| Endpoint | Description |
|----------|-------------|
| `GET /` | Welcome message with available endpoints |
| `GET /health` | Health check used by ALB target group and CodeDeploy validation |
| `GET /info` | App version, Node.js version, uptime, and memory usage |
| `GET /deploy-info` | Deployment metadata (deployment ID, group, timestamp) |

## Project Structure

```
├── src/
│   ├── app.js                # Express application and route definitions
│   └── server.js             # Server entry point
├── tests/
│   └── app.test.js           # API tests using Bun's built-in test runner
├── scripts/                  # CodeDeploy lifecycle hook scripts
│   ├── stop_app.sh           # ApplicationStop: kills existing process
│   ├── before_install.sh     # BeforeInstall: cleans old files, installs Bun + pm2
│   ├── after_install.sh      # AfterInstall: runs bun install for production deps
│   ├── start_app.sh          # ApplicationStart: starts app with pm2 via Bun
│   └── validate_service.sh   # ValidateService: curls /health to confirm deployment
├── docs/
│   ├── pipeline-architecture.svg
│   └── bluegreen-architecture.svg
├── buildspec.yml             # CodeBuild: install, test, build, and artifact config
├── appspec.yml               # CodeDeploy: file mapping and lifecycle hook config
├── Dockerfile                # For ECS Fargate deployment path (future)
├── package.json
└── bun.lockb
```

## Local Development

```bash
# Install dependencies
bun install

# Run in development mode (auto-restart on file changes)
bun run dev

# Run tests
bun test

# Start in production mode
bun run start
```

## Pipeline Setup

### Prerequisites

- AWS account with IAM permissions for CodeCommit, CodeBuild, CodeDeploy, CodePipeline, EC2, S3, SNS, and IAM
- AWS CLI configured locally
- Bun installed locally (`curl -fsSL https://bun.sh/install | bash`)
- git-remote-codecommit (`pip install git-remote-codecommit`)

### 1. Push to CodeCommit

```bash
git init
git add .
git commit -m "Initial commit"
git remote add origin codecommit::us-east-1://aws-pipeline-demo
git push origin main
```

### 2. Create CodeBuild Project

- Source: CodeCommit repository `aws-pipeline-demo`, branch `main`
- Environment: Amazon Linux managed image, Standard runtime
- Buildspec: `buildspec.yml` (from repo root)
- Artifacts: S3 bucket with zip packaging
- Cache: S3 caching enabled for `node_modules` and Bun runtime

### 3. Create CodeDeploy Application

- Application: `aws-pipeline-demo`, EC2/On-premises
- Deployment group: Blue/green deployment type
- Environment: Auto Scaling Group with launch template
- Load balancer: ALB target group on port 3000, health check `/health`
- Traffic rerouting: Reroute immediately
- Original instances: Terminate after 5 minutes

### 4. Create CodePipeline

- Source stage: CodeCommit with CloudWatch Events trigger
- Build stage: CodeBuild project
- Approval stage: Manual approval with SNS email notification
- Deploy stage: CodeDeploy blue/green deployment group

### IAM Roles Required

| Role | Trusted Service | Key Policies |
|------|----------------|--------------|
| EC2CodeDeployRole | ec2.amazonaws.com | AmazonEC2RoleforAWSCodeDeploy, AmazonSSMManagedInstanceCore |
| CodeDeployServiceRole | codedeploy.amazonaws.com | Blue/green permissions (AutoScaling, EC2, ELB, S3, IAM PassRole) |
| CodeBuild Service Role | codebuild.amazonaws.com | S3 artifact access, CodeCommit pull, CloudWatch logs |
| CodePipeline Service Role | codepipeline.amazonaws.com | S3, CodeCommit, CodeBuild, CodeDeploy, SNS publish |

## Lessons Learned

**IAM is the hardest part.** Blue/green deployments require CodeDeploy to create Auto Scaling Groups, launch EC2 instances, and modify ALB target groups, each needing specific permissions. The `iam:PassRole` permission is easy to miss and causes cryptic errors.

**Build time vs. build speed.** CodeBuild on-demand containers take ~3 minutes to provision regardless of what you build. Actual build commands (install + test) run in under 10 seconds with Bun. S3 caching eliminates redundant dependency downloads on subsequent builds. In production, reserved capacity or Lambda compute would reduce cold start time.

**Docker Hub rate limits are real.** Attempting to use custom Docker images (`oven/bun:1`) from Docker Hub hit unauthenticated pull rate limits. For production, push custom images to Amazon ECR to avoid this.

**Blue/green creates new ASGs every deployment.** CodeDeploy doesn't update instances in-place, it clones the entire ASG, deploys to the clone, shifts traffic, and terminates the original. The first ASG you create is just a template that gets replaced on the first deployment.

**SNS permissions are on the pipeline role.** The approval stage notification is triggered by CodePipeline, not CodeBuild, the `sns:Publish` permission belongs on the pipeline's service role, not the build role.

## Cost Considerations

| Resource | Cost |
|----------|------|
| CodePipeline | 1 free pipeline/month, then $1/pipeline/month |
| CodeBuild | 100 free build minutes/month (general1.small) |
| EC2 t3.micro | Free tier eligible (750 hrs/month for 12 months) |
| ALB | ~$16/month + data processing |
| S3 | Minimal (artifact storage + cache) |
| SNS | Free tier covers approval notifications |

**Tip:** Run `terraform destroy` or manually terminate resources when not actively developing to avoid ALB charges.

## Future Improvements

- [ ] Terraform modules to codify the entire infrastructure
- [ ] ECS Fargate deployment path using the included Dockerfile
- [ ] CloudWatch alarms with auto-remediation Lambda
- [ ] Canary deployments with traffic percentage shifting
- [ ] Automated rollback based on CloudWatch metrics

## Author

**Jessica Chioma Chimex** [Portfolio](https://www.augusthottie.com/)

AWS Certified Cloud Practitioner | AWS Certified Solutions Architect Associate