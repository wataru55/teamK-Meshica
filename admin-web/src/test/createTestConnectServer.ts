import type { ConnectRouter } from "@connectrpc/connect";
import { fastifyConnectPlugin } from "@connectrpc/connect-fastify";
import { fastify } from "fastify";

export type TestConnectServer = {
  baseUrl: string;
  close: () => Promise<void>;
};

export async function createTestConnectServer(
  routes: (router: ConnectRouter) => void,
): Promise<TestConnectServer> {
  const server = fastify();

  await server.register(fastifyConnectPlugin, {
    routes,
  });

  const baseUrl = await server.listen({
    host: "127.0.0.1",
    port: 0,
  });

  return {
    baseUrl,
    close: async () => {
      await server.close();
    },
  };
}
