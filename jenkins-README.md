Jenkins setup notes:
1. Create a Pipeline job pointing to this repo.
2. Add credentials:
   - ID: dockerhub-credentials (username/password for Docker Hub)
3. Optional: Create a credential with ID DOCKERHUB_REPO to store repo string.
4. Run pipeline; it will build the image and push to Docker Hub.