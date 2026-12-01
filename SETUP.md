# One-time setup (run in Google Cloud Shell)

Replace the first three values, then paste the block into Cloud Shell.

```bash
PROJECT_ID="your-project-id"
GITHUB_REPO="your-github-username/your-repo-name"
REGION="us-central1"

PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
gcloud config set project $PROJECT_ID

# 1. Enable required APIs
gcloud services enable compute.googleapis.com iam.googleapis.com \
  iamcredentials.googleapis.com sts.googleapis.com cloudresourcemanager.googleapis.com

# 2. Bucket to store Terraform state
gcloud storage buckets create gs://${PROJECT_ID}-tfstate --location=$REGION
gcloud storage buckets update gs://${PROJECT_ID}-tfstate --versioning

# 3. Service account that Terraform will use
gcloud iam service-accounts create terraform-sa --display-name="Terraform"
SA="terraform-sa@${PROJECT_ID}.iam.gserviceaccount.com"
gcloud projects add-iam-policy-binding $PROJECT_ID --member="serviceAccount:$SA" --role="roles/compute.admin"
gcloud projects add-iam-policy-binding $PROJECT_ID --member="serviceAccount:$SA" --role="roles/iam.serviceAccountUser"
gcloud storage buckets add-iam-policy-binding gs://${PROJECT_ID}-tfstate \
  --member="serviceAccount:$SA" --role="roles/storage.objectAdmin"

# 4. Let GitHub (only your repo) act as that service account, no keys needed
gcloud iam workload-identity-pools create github-pool --location=global
gcloud iam workload-identity-pools providers create-oidc github-provider \
  --location=global --workload-identity-pool=github-pool \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
  --attribute-condition="assertion.repository=='${GITHUB_REPO}'"
gcloud iam service-accounts add-iam-policy-binding $SA \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/github-pool/attribute.repository/${GITHUB_REPO}"

# 5. Print the values you need for GitHub
echo "GCP_PROJECT_ID       = $PROJECT_ID"
echo "TF_STATE_BUCKET      = ${PROJECT_ID}-tfstate"
echo "GCP_SERVICE_ACCOUNT  = $SA"
echo "GCP_WIF_PROVIDER     = projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/github-pool/providers/github-provider"
```

# GitHub side

1. Create a repo and push these files to the `main` branch.
2. Repo > Settings > Secrets and variables > Actions > New repository secret.
   Add the four values printed above, using exactly those names.
3. Push a change (or Actions tab > Terraform > Run workflow). The VM gets created.
4. To delete it and stop all cost: Actions > Terraform > Run workflow > choose `destroy`.
