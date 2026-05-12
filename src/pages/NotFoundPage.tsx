import { Link } from "react-router-dom";
import { Compass } from "lucide-react";
import { EmptyState } from "@/components/ui/EmptyState";

export function NotFoundPage() {
  return (
    <div className="animate-fade-in pt-6">
      <EmptyState
        icon={Compass}
        title="Pagina niet gevonden"
        description="Deze route bestaat (nog) niet. Ga terug naar de start om verder te gaan."
        action={
          <Link to="/" className="sv-btn-primary mt-3">
            Naar start
          </Link>
        }
      />
    </div>
  );
}
