FROM node:20-alpine AS build

WORKDIR /app

RUN apk add --no-cache libc6-compat

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY . .
RUN yarn build

FROM node:20-alpine AS runtime

WORKDIR /app

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
ENV PORT=5003

COPY --from=build /app/package.json ./package.json
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/.next ./.next
COPY --from=build /app/public ./public

EXPOSE 5003

# Exec form: next gets SIGTERM directly and stops at once on deploy, instead
# of sh swallowing it until Docker kills the container after 10 s.
CMD ["node_modules/.bin/next", "start", "-H", "0.0.0.0", "-p", "5003"]
