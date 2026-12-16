import type { Settings } from '../lib/types';

/** Built-in logos shipped with the site (public/logos). An admin can replace them in Club settings. */
export const DEFAULT_LOGO = '/logos/lifesmart.png';
export const DEFAULT_TMI_LOGO = '/logos/toastmasters.png';

/** LifeSMART logo on a white tile, so its dark tagline stays readable on the blue header. */
export function ClubLogo({ settings, className = 'h-10' }: { settings: Settings; className?: string }) {
  return (
    <span className="inline-flex flex-none items-center rounded-xl bg-white px-2.5 py-1.5 shadow-sm">
      <img src={settings.logoUrl || DEFAULT_LOGO} alt={settings.clubName || 'LifeSMART'} className={`${className} w-auto object-contain`} />
    </span>
  );
}

export function TmiLogo({ settings, className = 'h-12' }: { settings: Settings; className?: string }) {
  return <img src={settings.tmiLogoUrl || DEFAULT_TMI_LOGO} alt="Toastmasters International" className={`${className} w-auto flex-none object-contain`} />;
}
