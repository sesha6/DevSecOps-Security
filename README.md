# DevSecOps Security Automation

## 1. Project Overview

This project demonstrates an automated DevSecOps security pipeline using GitHub Actions, Python, Bandit, Trivy, and Docker.

The objective is to integrate security checks into the CI/CD workflow so that application code, dependencies, and container images are scanned for potential security vulnerabilities before they are considered ready for release.

The pipeline automatically executes application tests, performs static security analysis, scans dependencies and filesystem contents, builds a Docker image, and scans the resulting image for vulnerabilities.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| GitHub | Source code management |
| GitHub Actions | CI/CD automation |
| Python | Application development |
| Pytest | Application unit testing |
| Bandit | Python source code security scanning |
| pip | Python dependency management |
| Trivy | Filesystem and container image vulnerability scanning |
| Docker | Container image creation |

## 3. Project Architecture

### DevSecOps Pipeline Flow

```text
       Developer
           |
           v
      GitHub Push
           |
           v
    GitHub Repository
           |
           v
    GitHub Actions
           |
           v
    Checkout Source Code
           |
           v
    Install Dependencies
           |
           v
       Unit Tests
           |
           v
    Bandit Security Scan
           |
           v
    Trivy Filesystem Scan
           |
           v
      Docker Build
           |
           v
     Trivy Image Scan
           |
           v
    Security Scan Results
```

**Pipeline principle:** Security checks are integrated into the CI workflow rather than being performed manually after application development.

## 4. Repository Structure

```text
DevSecOps-Security/
│
├── .github/
│   └── workflows/
│       └── security-ci.yml
│
├── app/
│   ├── app.py
│   └── requirements.txt
│
├── tests/
│   └── test_app.py
│
├── .dockerignore
├── Dockerfile
└── README.md
```

### File Responsibilities

| File | Responsibility |
|---|---|
| `security-ci.yml` | Defines automated GitHub Actions security pipeline |
| `app/app.py` | Python application source code |
| `app/requirements.txt` | Python application dependencies |
| `tests/test_app.py` | Unit test cases |
| `Dockerfile` | Defines the application container image |
| `.dockerignore` | Excludes unnecessary files from Docker build context |
| `README.md` | Project documentation |

## 5. Prerequisites

Install the following tools for local practice:

- Git
- Python 3
- pip
- Docker Desktop or Docker Engine

Verify installations:

```bash
git --version
python --version
pip --version
docker --version
```

Docker must be running before executing Docker build commands.

## 6. Step 1 – Clone the Repository

Clone the project:

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
```

Navigate to the project:

```bash
cd DevSecOps-Security
```

Verify the directory structure:

```bash
ls -R
```

## 7. Step 2 – Install Python Dependencies

Navigate to the application directory:

```bash
cd app
```

Install application dependencies:

```bash
pip install -r requirements.txt
```

Return to the repository root:

```bash
cd ..
```

## 8. Step 3 – Execute Unit Tests

Run the application unit tests:

```bash
python -m pytest tests/ -v
```

Purpose:

- Verify application functionality.
- Identify application-level failures.
- Ensure code changes do not break existing functionality.

Expected result: All configured test cases should pass.

## 9. Step 4 – Perform Static Security Analysis Using Bandit

Bandit is a Python security scanning tool that identifies potentially unsafe coding practices.

Install Bandit:

```bash
pip install bandit
```

Run the security scan:

```bash
bandit -q -r app -x app/tests
```

Bandit checks Python source code for security issues such as:

- Hardcoded passwords and secrets.
- Insecure function usage.
- Unsafe subprocess execution.
- Potential injection vulnerabilities.
- Weak cryptographic practices.

Review the scan output and investigate reported findings.

**Important:** If the workflow uses a Bandit exclusion or skipped rule, document the reason and ensure the exception is justified.

## 10. Step 5 – Perform Filesystem Security Scanning Using Trivy

Trivy scans the repository filesystem for vulnerabilities and other security issues.

Install Trivy locally using the official installation instructions:

https://trivy.dev/latest/getting-started/installation/

Run a filesystem vulnerability scan:

```bash
trivy fs .
```

Run a scan focused on vulnerabilities:

```bash
trivy fs --scanners vuln .
```

Trivy can identify:

- Vulnerable application dependencies.
- OS package vulnerabilities where applicable.
- Misconfigurations supported by the selected scanners.
- Exposed secrets when secret scanning is enabled.

The CI pipeline performs filesystem scanning before the Docker image is built.

## 11. Step 6 – Build the Docker Image

Build the application container image from the repository root:

```bash
docker build -t devsecops-python-app:latest .
```

Verify the image:

```bash
docker images
```

Inspect the image:

```bash
docker inspect devsecops-python-app:latest
```

Run the container if the application exposes a suitable runtime interface:

```bash
docker run --rm devsecops-python-app:latest
```

The exact runtime behavior depends on the application entry point configured in the Dockerfile.

## 12. Step 7 – Perform Docker Image Security Scanning

Trivy also scans the built Docker image for vulnerabilities.

Execute:

```bash
trivy image devsecops-python-app:latest
```

Scan only vulnerabilities:

```bash
trivy image --scanners vuln devsecops-python-app:latest
```

The image scan helps identify vulnerabilities in:

- Operating system packages.
- Installed application dependencies.
- Container image components.

Review the findings and update vulnerable dependencies or base images where appropriate.

## 13. Step 8 – GitHub Actions Automation

The project contains:

```text
.github/workflows/security-ci.yml
```

This workflow automates the security pipeline.

### Pipeline Execution

1. **Checkout:** Downloads the repository source code.
2. **Dependency Installation:** Installs Python dependencies.
3. **Unit Testing:** Executes application tests.
4. **Bandit Scan:** Performs Python source code security analysis.
5. **Trivy Filesystem Scan:** Checks the repository filesystem for vulnerabilities.
6. **Docker Build:** Builds the application container image.
7. **Trivy Image Scan:** Scans the built image for vulnerabilities.

### Triggering the Pipeline

Whenever you push a new commit to the configured branch, GitHub Actions can automatically execute the workflow according to the trigger rules in `security-ci.yml`.

Example:

```bash
git add .
git commit -m "Update application security configuration"
git push origin main
```

### Verify Pipeline Execution

1. Open your GitHub repository.
2. Navigate to the Actions tab.
3. Select the Security CI workflow.
4. Open the latest execution.
5. Review individual job steps.
6. Inspect Bandit and Trivy scan output.

A successful workflow indicates that all configured steps completed successfully. It does not automatically mean the application has zero vulnerabilities.

## 14. Understanding the Security Scanning Tools

| Tool | What it scans | Example finding |
|---|---|---|
| Bandit | Python source code | Insecure function usage |
| Trivy FS | Repository filesystem | Vulnerable dependencies |
| Trivy Image | Docker image | Vulnerable OS packages |

### Why Do We Use Trivy Twice?

**First scan – Filesystem scanning**

Checks the application repository and its dependencies before the Docker image is created.

**Second scan – Container image scanning**

Checks the final built image, including its operating system packages and installed application components.

Both scans are useful because a secure application dependency list does not guarantee that the final container image is free from vulnerabilities.

## 15. Real-World DevSecOps Scenarios

### Scenario 1 – Developer Introduces Vulnerable Python Code

A developer commits Python code containing an insecure function.

- GitHub triggers the workflow.
- Bandit scans the source code.
- The security finding appears in the Actions logs.
- The developer investigates and fixes the issue.

### Scenario 2 – Vulnerable Dependency

A Python dependency contains a known vulnerability.

- Trivy filesystem scanning identifies the vulnerable package when supported by the scan configuration and vulnerability database.
- The team reviews the affected package.
- The dependency is upgraded to a secure version.
- The pipeline is executed again.

### Scenario 3 – Vulnerable Docker Base Image

The Docker image contains outdated operating system packages.

- Docker builds the image.
- Trivy scans the image.
- Vulnerable packages are reported.
- The Docker base image or affected packages are updated.
- The image is rebuilt and rescanned.

## 16. Troubleshooting

| Problem | Possible Cause | Solution |
|---|---|---|
| GitHub Actions not starting | Incorrect workflow path or trigger | Check `.github/workflows/security-ci.yml` |
| Python dependency installation fails | Invalid package version | Review `requirements.txt` |
| Pytest fails | Application or test failure | Inspect test output |
| Bandit reports issues | Potentially insecure code | Review findings and fix source |
| Trivy filesystem scan fails | Scanner or database issue | Check scanner logs and connectivity |
| Docker build fails | Dockerfile or dependency issue | Inspect build output |
| Trivy image scan fails | Image not built or incorrect tag | Verify with `docker images` |

## 17. Security Best Practices

- Scan application source code before building container images.
- Regularly update Python dependencies.
- Use trusted and maintained Docker base images.
- Avoid hardcoding credentials and API keys.
- Never commit secrets to GitHub.
- Review Trivy and Bandit findings instead of blindly suppressing them.
- Pin GitHub Actions to reviewed versions or commit SHAs for hardened production workflows.
- Use appropriate GitHub Actions permissions.
- Keep Docker images minimal.
- Rebuild images regularly to incorporate security updates.

## 18. Future Enhancements

The project can be extended with:

- SonarQube for code quality analysis.
- OWASP Dependency-Check for dependency vulnerability analysis.
- Docker image publishing to Amazon ECR or GitHub Container Registry.
- SBOM generation using Trivy.
- Container image signing and verification.
- GitHub security reporting and SARIF integration.
- Deployment to Kubernetes or AWS EKS.
- Admission control and runtime security monitoring.

## 19. Learning Outcomes

After completing this project, you should understand:

1. How GitHub Actions automates security checks.
2. How Bandit identifies Python security issues.
3. How Trivy performs filesystem vulnerability scanning.
4. How Docker images are built and scanned.
5. Why security scanning is required at multiple stages.
6. How to investigate and remediate security findings.
7. How DevSecOps integrates security into CI/CD pipelines.

## 20. Project Summary

This project demonstrates a practical DevSecOps security automation pipeline using GitHub Actions, Python, Bandit, Trivy, and Docker.

By integrating automated testing, source code security analysis, filesystem scanning, and container image scanning, the project demonstrates how security can be incorporated into the software delivery lifecycle.

**Environment:** GitHub Actions with a GitHub-hosted runner.

**Image publishing:** Not included in the current pipeline. The Docker image is built and scanned locally within the GitHub Actions runner.

**Deployment:** Kubernetes/EKS deployment is outside the current implementation.

**Project Goal:** Shift security left by identifying potential vulnerabilities early in the application development and CI/CD lifecycle.
