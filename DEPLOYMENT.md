# Render reviewer sandbox

Use the included [render.yaml](render.yaml) Blueprint with the repository's main branch. The Docker entry point refuses to start without a random access token. Configure the Blueprint in your own Render workspace; it generates a unique token per service. Do not publish or commit the token. This is a single-project reviewer sandbox, not user authentication or multi-tenant isolation.

1. Connect this repository in Render and choose **New → Blueprint**. Select the free service plan, inspect the changes, and apply.
2. Configure model credentials (if listed in the Blueprint) in the Render dashboard. Use a model supported by Chat Completions and JSON mode where applicable. Never put the OpenAI API key in Flutter or GitHub. Missing credentials leave the service in demo mode locally. Live model calls may incur costs.
3. Once deployed, verify the HTTPS URL's `/health` response. Protected endpoints require `Authorization: Bearer <reviewer-token>`.
4. For a private developer build only, provide the HTTPS backend URL and `--dart-define=PORTFOLIO_ACCESS_TOKEN=<reviewer-token>`. Build-time tokens are extractable; do not distribute such a binary or share the token publicly. Replace this gateway with real user authentication before production.

Render free instances spin down and may take time to wake; the free tier's ephemeral filesystem loses data on restart or redeploy. SQLite is for fictional demo records only. Paid persistent disks or a separately provisioned database are needed for durable hosted records. Render monthly usage limits apply.

The Dockerfile and authorization tests are included. A live deployment and container build have not yet been verified.
