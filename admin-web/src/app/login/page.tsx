import { LoginContainer } from "@/features/auth";

export const metadata = {
  title: "Login",
};

export default function LoginPage() {
  return (
    <main className="flex min-h-svh items-center justify-center px-4 py-10">
      <LoginContainer />
    </main>
  );
}
