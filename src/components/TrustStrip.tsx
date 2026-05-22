import { CheckCircle, Star, Package, Lock } from "lucide-react";

const TRUST_ITEMS = [
  { icon: CheckCircle, text: "1,000+ Happy Customers", color: "text-green-600" },
  { icon: Star, text: "Zero Negative Reviews", color: "text-amber-500" },
  { icon: Package, text: "Fast Delivery", color: "text-blue-600" },
  { icon: Lock, text: "Secure Checkout", color: "text-primary" },
];

const TrustStrip = () => {
  return (
    <div className="w-full bg-secondary/40 border-b border-border/30">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-center gap-4 md:gap-6 py-2 overflow-x-auto scrollbar-hide" style={{ scrollbarWidth: 'none' }}>
          {TRUST_ITEMS.map(({ icon: Icon, text, color }) => (
            <div key={text} className="flex items-center gap-1.5 flex-shrink-0">
              <Icon className={`h-3.5 w-3.5 ${color}`} />
              <span className="text-[11px] md:text-xs font-medium text-foreground/70 whitespace-nowrap">{text}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

export default TrustStrip;
