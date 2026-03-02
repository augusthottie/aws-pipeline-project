# AWS CI/CD Pipeline Demo

End-to-end AWS-native CI/CD pipeline demonstrating blue/green deployments using CodeCommit, CodeBuild, CodeDeploy, and CodePipeline.

## Architecture

```
CodeCommit → CodeBuild → [Approval Gate] → CodeDeploy
                |                              |
           Run tests &                   Blue/Green to
           Build artifact                EC2 / ECS Fargate
                                              |
                                         ALB routes
                                         traffic
```

## Tech Stack

- **Application**: Node.js / Express API
- **Source Control**: AWS CodeCommit
- **Build**: AWS CodeBuild
- **Deploy**: AWS CodeDeploy (EC2 blue/green) + ECS Fargate
- **Pipeline Orchestration**: AWS CodePipeline
- **Infrastructure**: Terraform
- **Notifications**: AWS SNS
- **Monitoring**: AWS CloudWatch

## Local Development

```bash
# Install dependencies
bun install

# Run in development mode (auto-restart on changes)
bun run dev

# Run tests
bun test
```

## API Endpoints

| Endpoint       | Description                                  |
| -------------- | -------------------------------------------- |
| `GET /`        | Welcome message with available endpoints     |
| `GET /health`  | Health check (used by ALB + CodeDeploy)      |
| `GET /info`    | App version, uptime, and memory usage        |
| `GET /deploy-info` | Deployment metadata from CodeDeploy      |

## Project Structure

```
├── src/
│   ├── app.js              # Express application
│   └── server.js           # Server entry point
├── tests/
│   └── app.test.js         # API endpoint tests
├── scripts/                # CodeDeploy lifecycle scripts
│   ├── before_install.sh   # Clean up + install Node.js
│   ├── after_install.sh    # npm install
│   ├── start_app.sh        # Start app with pm2
│   ├── stop_app.sh         # Stop existing app
│   └── validate_service.sh # Health check after deploy
├── appspec.yml             # CodeDeploy deployment spec
├── buildspec.yml           # CodeBuild build spec
├── Dockerfile              # For ECS Fargate deployment
└── package.json
```

## Pushing to CodeCommit

```bash
# Option 1: HTTPS with git-remote-codecommit (recommended)
pip install git-remote-codecommit
git remote add codecommit codecommit::us-east-1://aws-pipeline-demo

# Option 2: HTTPS with IAM Git credentials
# Generate credentials in IAM Console → Your User → Security Credentials → HTTPS Git credentials
git remote add codecommit https://git-codecommit.us-east-1.amazonaws.com/v1/repos/aws-pipeline-demo

# Push
git push codecommit main
```

## Author

Jessica Chioma Chimex — [Portfolio](https://www.augusthottie.com/)
