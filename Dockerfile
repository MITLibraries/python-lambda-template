FROM public.ecr.aws/lambda/python:3.13

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR ${LAMBDA_TASK_ROOT}

# Copy project metadata (exact uv.lock required; export validates it with --locked)
COPY pyproject.toml uv.lock ./

# Install locked runtime dependencies only
RUN uv export --locked --no-dev --no-emit-project \
        --format requirements.txt --output-file /tmp/requirements.txt && \
    uv pip install --system --no-deps -r /tmp/requirements.txt \
        --target "${LAMBDA_TASK_ROOT}"

# Copy project files
COPY . ${LAMBDA_TASK_ROOT}/

# Default handler. See README for how to override to a different handler.
CMD [ "lambdas.my_function.lambda_handler" ]
