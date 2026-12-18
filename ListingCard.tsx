import Link from "next/link";
import { Listing, money } from "@/lib/data";
export default function ListingCard({item}:{item:Listing}){return <Link className="listing" href={`/listing/${item.id}`}><div className="listingImage"><span>{item.category}</span><b>{item.title.slice(0,1).toUpperCase()}</b></div><div className="listingBody"><small>{item.location}</small><h3>{item.title}</h3><strong>{money(item.price)}</strong><small>{item.condition || "See details"}</small></div></Link>}
