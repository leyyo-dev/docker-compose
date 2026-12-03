// The sample function of ly-lambda, used when LY_LAMBDA_TASK is unset: answers an API Gateway
// HTTP event with 200 and the path it was called with.
export const handler = async (event) => ({
  statusCode: 200,
  headers: { 'content-type': 'application/json' },
  body: JSON.stringify({ ok: true, path: event.rawPath ?? null }),
});
