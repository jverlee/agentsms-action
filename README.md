# AgentSMS text message

Get a text on your phone when a GitHub Actions workflow fails or finishes.

```yaml
      - name: Text me if this failed
        if: failure()
        uses: jverlee/agentsms-action@v1
        with:
          api-key: ${{ secrets.AGENTSMS_KEY }}
```

Put it last in the job. You get the workflow name, the branch and a link to the run.

## Set up once

1. Get a key: run the short script in [this guide](https://agentsms.dev/guides/text-yourself-from-a-script), open the link it prints, enter your phone number and reply 1.
2. Save the key as a repository secret named `AGENTSMS_KEY`, under Settings > Secrets and variables > Actions.

There's no phone number to rent.

## Text yourself when it finishes

```yaml
      - name: Text me the result
        if: always()
        continue-on-error: true
        uses: jverlee/agentsms-action@v1
        with:
          api-key: ${{ secrets.AGENTSMS_KEY }}
          message: "Deploy finished: ${{ job.status }}"
```

`continue-on-error` keeps a passing run green if the text can't be sent.

## Inputs

| Input | Required | What it does |
| --- | --- | --- |
| `api-key` | yes | Your AgentSMS key, from a secret |
| `message` | no | Up to 480 characters. The default says the workflow failed, so set your own message with `always()` |
| `to` | no | The name of someone who agreed to get your texts (Pro). Leave it out to text yourself |

## Good to know

- Free for 3 texts a day to your own phone. Pro is $9 a month for 500 texts, shared across up to 20 people who have each agreed by replying 1.
- US phone numbers only.
- If a text can't be sent, the step fails and the log says why.
- `failure()` only looks at the current job. To cover several jobs, add a last job with `needs: [test, deploy]` and `if: failure()`.
- GitHub doesn't give secrets to runs started from a fork or by Dependabot, so those can't text you.

More examples: https://agentsms.dev/guides/text-when-github-actions-fails

Made by the maker of [AgentSMS](https://agentsms.dev).
