export type Listing = {
  id: string; title: string; category: string; price: number; location: string;
  condition?: string; description?: string; image_url?: string | null; seller_name?: string;
};
export const demoListings: Listing[] = [
 {id:"demo-phone",title:"Smartphone in excellent condition",category:"Electronics",price:450000,location:"Kampala, Uganda",condition:"Used",description:"A sample listing. Replace with a seller's real product details."},
 {id:"demo-sofa",title:"Modern three-seater sofa",category:"Home & Furniture",price:850000,location:"Wakiso, Uganda",condition:"New",description:"A sample listing. Ask the seller about delivery and dimensions."},
 {id:"demo-maize",title:"Clean maize grain available",category:"Food & Agriculture",price:1800,location:"Mbale, Uganda",condition:"New",description:"Sample agricultural listing. Confirm quantity and unit with seller."},
 {id:"demo-bike",title:"Mountain bicycle",category:"Vehicles & Transport",price:320000,location:"Entebbe, Uganda",condition:"Used",description:"Sample listing. Inspect before purchase."},
 {id:"demo-house",title:"Two-bedroom rental home",category:"Property",price:650000,location:"Kira, Wakiso, Uganda",condition:"Rental",description:"Sample property listing. Confirm terms and viewing arrangements."},
 {id:"demo-service",title:"Electrical installation services",category:"Services",price:0,location:"Kampala, Uganda",condition:"Service",description:"Sample service listing. Request a quotation."}
];
export const categories = ["Electronics & Technology","Home & Furniture","Beauty & Personal Care","Fashion & Clothing","Food & Agriculture","Equipment & Machinery","Services","Property & Real Estate","Vehicles & Transport","Education & Office"];
export const money = (n:number) => n ? `UGX ${new Intl.NumberFormat("en-UG").format(n)}` : "Contact for price";
