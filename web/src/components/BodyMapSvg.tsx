import React, { useMemo } from 'react';
import { BACK_BODY_PATHS, FRONT_BODY_PATHS } from '../data/bodyPaths';
import type { MuscleRegion } from '../types/models';
import { isStructuralSlug, slugToMuscleRegion } from '../utils/bodyMapLogic';

export type BodyMapPerspective = 'Dual View' | 'Anterior' | 'Posterior';

const VIEW_BOXES: Record<BodyMapPerspective, string> = {
  'Dual View': '0 95 1445 1280',
  Anterior: '0 95 727 1280',
  Posterior: '718 95 727 1280',
};

export interface RegionSvgStyle {
  fill: string;
  fillOpacity: number;
  stroke?: string;
  strokeWidth?: number;
}

export interface BodyMapSvgProps {
  perspective?: BodyMapPerspective;
  getRegionStyle: (region: MuscleRegion) => RegionSvgStyle;
  onRegionClick?: (region: MuscleRegion) => void;
  className?: string;
}

/** Shared anatomical SVG body map renderer for recovery and muscle selection views. */
export const BodyMapSvg: React.FC<BodyMapSvgProps> = ({
  perspective = 'Dual View',
  getRegionStyle,
  onRegionClick,
  className = 'h-[320px] w-full max-w-[440px] select-none',
}) => {
  const pathGroups = useMemo(() => {
    if (perspective === 'Anterior') return FRONT_BODY_PATHS;
    if (perspective === 'Posterior') return BACK_BODY_PATHS;
    return [...FRONT_BODY_PATHS, ...BACK_BODY_PATHS];
  }, [perspective]);

  return (
    <svg viewBox={VIEW_BOXES[perspective]} className={className}>
      {pathGroups.map((group, gIdx) => {
        const structural = isStructuralSlug(group.slug);
        const region = slugToMuscleRegion(group.slug);
        const style =
          !structural && region
            ? getRegionStyle(region)
            : {
                fill: structural ? 'rgba(130, 138, 148, 0.25)' : 'rgba(150, 150, 150, 0.35)',
                fillOpacity: structural ? 0.5 : 0.62,
                stroke: 'rgba(18,20,23,0.55)',
                strokeWidth: 1.5,
              };

        const allPaths = [...group.common, ...group.left, ...group.right];
        return (
          <g
            key={`${group.slug}-${gIdx}`}
            onClick={() => region && onRegionClick?.(region)}
            className={region && onRegionClick ? 'cursor-pointer transition-opacity hover:opacity-90' : ''}
          >
            {allPaths.map((d, pIdx) => (
              <path
                key={pIdx}
                d={d}
                fill={style.fill}
                fillOpacity={style.fillOpacity}
                stroke={style.stroke ?? 'rgba(18,20,23,0.55)'}
                strokeWidth={style.strokeWidth ?? 1.5}
              />
            ))}
          </g>
        );
      })}
    </svg>
  );
};
