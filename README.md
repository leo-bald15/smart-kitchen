# CocinaInteligente - Bedrock MVP

AI-powered WhatsApp meal planning assistant for Mexican families using AWS Bedrock.

## Features
- 🤖 Personalized meal recommendations via WhatsApp
- 📚 Recipe knowledge base with Bedrock integration
- 💰 Budget-aware meal planning
- 📊 Learning from user feedback
- 📅 Automated daily menu generation
- 🧠 Prefers what families actually like

## Cost
- **Total Monthly:** ~$40-50 for 100 families
- Bedrock: $18
- OpenSearch: $8
- WhatsApp: $15-25
- Everything else: Free tier

## Quick Start

### Prerequisites
- AWS Account
- Anthropic API key
- WhatsApp Business Account
- Terraform 1.6+
- Python 3.12

### Deploy

```bash
# 1. Clone repo
git clone <repo>
cd cocina-inteligente-bedrock

# 2. Build Lambda functions
chmod +x lambdas/build_lambdas.sh
./lambdas/build_lambdas.sh

# 3. Configure
cp terraform/environments/dev.tfvars.example terraform/environments/dev.tfvars
# Edit with your API keys

# 4. Deploy
cd terraform
terraform init
terraform apply -var-file=environments/dev.tfvars

# 5. Get webhook URL
terraform output webhook_url
# Add to WhatsApp Business Platform
```

## Architecture
- **Bedrock**: Recipe/pricing knowledge base with semantic search
- **Lambda**: Chat handler + menu generator (serverless)
- **DynamoDB**: User profiles and learning data (free tier)
- **S3**: Recipe files for knowledge base
- **API Gateway**: WhatsApp webhook endpoint
- **EventBridge**: Scheduled daily/weekly tasks

## File Structure
```
.
├── terraform/           # Infrastructure as code
│   ├── *.tf            # Configuration files
│   └── environments/   # Dev/prod tfvars
├── lambdas/
│   ├── chat_handler/   # WhatsApp message handler
│   ├── menu_generator/ # Daily menu generation
│   └── build_lambdas.sh
├── data/
│   ├── recipes/        # Meal data
│   └── pricing/        # Regional prices
├── .github/workflows/  # CI/CD
└── README.md
```

## Monitoring

```bash
# View logs
aws logs tail /aws/lambda/cocina-inteligente-chat-handler --follow

# Check costs
aws dynamodb describe-table --table-name cocina-inteligente-token-usage
```

## Next Steps (Phase 2)
- Direct Walmart API integration
- Price comparison across stores
- Photo-based waste logging
- Weekly savings reports
- Mercado Pago subscriptions

## Support
Issues? Check CloudWatch logs or GitHub issues.

## License
MIT
