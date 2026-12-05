import { ExternalLink, MapPinned } from 'lucide-react'
import PageHeader from '../../components/ui/PageHeader'

const mapUrl = 'https://www.openstreetmap.org/export/embed.html?bbox=123.65%2C9.50%2C124.72%2C10.22&layer=mapnik'

export default function BoholMapPage() {
  return <>
    <PageHeader eyebrow="REFERENCE MAP" title="Bohol Map" description="Explore Bohol’s mapped road network." action={<a className="button button-secondary" href="https://www.openstreetmap.org/#map=10/9.85/124.18" target="_blank" rel="noreferrer"><ExternalLink size={15} />Open full map</a>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span>Roads and place labels come from OpenStreetMap. CeresGo routes and stops are not drawn here; verify them with authorized sources before operational use.</span></div>
    <section className="panel bohol-map-panel">
      <div className="bohol-map-heading"><span><MapPinned size={19} /></span><div><h2>Bohol road network</h2><p>Pan and zoom to explore roads and towns across Bohol.</p></div></div>
      <div className="bohol-map-frame-wrap"><iframe className="bohol-map-frame" title="Interactive OpenStreetMap showing Bohol and its roads" src={mapUrl} loading="lazy" referrerPolicy="no-referrer" /></div>
      <div className="bohol-map-attribution">Map data © <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noreferrer">OpenStreetMap contributors</a></div>
    </section>
  </>
}
