import { Link, Outlet } from "react-router-dom";

export function AuthLayout() {
  return (
    <div className="flex min-h-screen flex-col bg-surface px-4 py-8">
      <div className="mx-auto w-full max-w-[400px] flex-1">
        <Link
          to="/"
          className="mb-8 inline-flex items-center gap-2 text-sm font-bold text-brand-primary"
        >
          <img
            src="/scan_find_logo.png"
            alt=""
            className="h-9 w-9 rounded-lg"
            width={36}
            height={36}
          />
          Scan & Vind
        </Link>
        <Outlet />
      </div>
    </div>
  );
}
