export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.2"
  }
  graphql_public: {
    Tables: {
      [_ in never]: never
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      graphql: {
        Args: {
          extensions?: Json
          operationName?: string
          query?: string
          variables?: Json
        }
        Returns: Json
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
  public: {
    Tables: {
      activity_log: {
        Row: {
          action: string
          actor_id: string | null
          created_at: string
          details: NonNullable<Json>
          id: string
          team_id: string | null
        }
        ComputedFields: never
        Insert: {
          action: string
          actor_id?: string | null
          created_at?: string
          details?: NonNullable<Json>
          id?: string
          team_id?: string | null
        }
        Update: {
          action?: string
          actor_id?: string | null
          created_at?: string
          details?: NonNullable<Json>
          id?: string
          team_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "activity_log_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      email_log: {
        Row: {
          created_at: string
          error: string | null
          id: string
          kind: string
          ok: boolean
          team_id: string
          to_email: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          error?: string | null
          id?: string
          kind: string
          ok: boolean
          team_id: string
          to_email: string
        }
        Update: {
          created_at?: string
          error?: string | null
          id?: string
          kind?: string
          ok?: boolean
          team_id?: string
          to_email?: string
        }
        Relationships: [
          {
            foreignKeyName: "email_log_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      members: {
        Row: {
          email: string
          food_allergy: string
          grade: string
          id: string
          is_primary_contact: boolean
          name: string
          parent_name: string
          parent_tel: string
          province: string
          school: string
          team_id: string
          tel: string
          travel_method: string
        }
        ComputedFields: never
        Insert: {
          email: string
          food_allergy: string
          grade: string
          id?: string
          is_primary_contact?: boolean
          name: string
          parent_name: string
          parent_tel: string
          province: string
          school: string
          team_id: string
          tel: string
          travel_method: string
        }
        Update: {
          email?: string
          food_allergy?: string
          grade?: string
          id?: string
          is_primary_contact?: boolean
          name?: string
          parent_name?: string
          parent_tel?: string
          province?: string
          school?: string
          team_id?: string
          tel?: string
          travel_method?: string
        }
        Relationships: [
          {
            foreignKeyName: "members_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      mentor_appointments: {
        Row: {
          created_at: string
          id: string
          meeting_at: string
          meeting_url: string | null
          mentor_name: string
          team_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          meeting_at: string
          meeting_url?: string | null
          mentor_name: string
          team_id: string
        }
        Update: {
          created_at?: string
          id?: string
          meeting_at?: string
          meeting_url?: string | null
          mentor_name?: string
          team_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mentor_appointments_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: true
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      payments: {
        Row: {
          created_at: string
          id: string
          reference_no: string | null
          reject_reason: string | null
          reviewed_at: string | null
          reviewed_by: string | null
          slip_path: string
          status: string
          team_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          reference_no?: string | null
          reject_reason?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          slip_path: string
          status?: string
          team_id: string
        }
        Update: {
          created_at?: string
          id?: string
          reference_no?: string | null
          reject_reason?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          slip_path?: string
          status?: string
          team_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "payments_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      pitch_slots: {
        Row: {
          created_at: string
          id: string
          position: number
          room: number
          starts_at: string
          status: string
          team_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          position: number
          room: number
          starts_at: string
          status?: string
          team_id: string
        }
        Update: {
          created_at?: string
          id?: string
          position?: number
          room?: number
          starts_at?: string
          status?: string
          team_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "pitch_slots_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: true
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      score_criteria: {
        Row: {
          created_at: string
          full_score: number
          id: string
          name: string
          round: string
          sort_order: number
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          full_score: number
          id?: string
          name: string
          round: string
          sort_order: number
        }
        Update: {
          created_at?: string
          full_score?: number
          id?: string
          name?: string
          round?: string
          sort_order?: number
        }
        Relationships: []
      }
      scores: {
        Row: {
          created_at: string
          id: string
          judge_no: number
          score: number
          score_criteria_id: string
          team_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          judge_no: number
          score: number
          score_criteria_id: string
          team_id: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          id?: string
          judge_no?: number
          score?: number
          score_criteria_id?: string
          team_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "scores_score_criteria_id_fkey"
            columns: ["score_criteria_id"]
            isOneToOne: false
            referencedRelation: "score_criteria"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "scores_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      selections: {
        Row: {
          called_at: string | null
          created_at: string
          id: string
          reserve_order: number | null
          stage: string
          team_id: string
        }
        ComputedFields: never
        Insert: {
          called_at?: string | null
          created_at?: string
          id?: string
          reserve_order?: number | null
          stage: string
          team_id: string
        }
        Update: {
          called_at?: string | null
          created_at?: string
          id?: string
          reserve_order?: number | null
          stage?: string
          team_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "selections_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      settings: {
        Row: {
          key: string
          updated_at: string
          value: NonNullable<Json>
        }
        ComputedFields: never
        Insert: {
          key: string
          updated_at?: string
          value: NonNullable<Json>
        }
        Update: {
          key?: string
          updated_at?: string
          value?: NonNullable<Json>
        }
        Relationships: []
      }
      sponsor_tiers: {
        Row: {
          id: string
          name: string
          sort_order: number
        }
        ComputedFields: never
        Insert: {
          id?: string
          name: string
          sort_order: number
        }
        Update: {
          id?: string
          name?: string
          sort_order?: number
        }
        Relationships: []
      }
      sponsors: {
        Row: {
          created_at: string
          id: string
          logo_path: string
          name: string
          sort_order: number
          tier_id: string
          website_url: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          logo_path: string
          name: string
          sort_order?: number
          tier_id: string
          website_url?: string | null
        }
        Update: {
          created_at?: string
          id?: string
          logo_path?: string
          name?: string
          sort_order?: number
          tier_id?: string
          website_url?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "sponsors_tier_id_fkey"
            columns: ["tier_id"]
            isOneToOne: false
            referencedRelation: "sponsor_tiers"
            referencedColumns: ["id"]
          },
        ]
      }
      submission_reviews: {
        Row: {
          created_at: string
          id: string
          reviewed_at: string
          reviewed_by: string | null
          status: string
          submission_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          reviewed_at?: string
          reviewed_by?: string | null
          status: string
          submission_id: string
        }
        Update: {
          created_at?: string
          id?: string
          reviewed_at?: string
          reviewed_by?: string | null
          status?: string
          submission_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "submission_reviews_submission_id_fkey"
            columns: ["submission_id"]
            isOneToOne: true
            referencedRelation: "submissions"
            referencedColumns: ["id"]
          },
        ]
      }
      submissions: {
        Row: {
          created_at: string
          id: string
          proposal_url: string | null
          round: number
          slides_url: string | null
          team_id: string
          updated_at: string
          video_public_confirmed: boolean
          video_url: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          proposal_url?: string | null
          round: number
          slides_url?: string | null
          team_id: string
          updated_at?: string
          video_public_confirmed?: boolean
          video_url?: string | null
        }
        Update: {
          created_at?: string
          id?: string
          proposal_url?: string | null
          round?: number
          slides_url?: string | null
          team_id?: string
          updated_at?: string
          video_public_confirmed?: boolean
          video_url?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "submissions_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
      teams: {
        Row: {
          camera_accepted_at: string | null
          created_at: string
          id: string
          name: string
          parents_accepted_at: string | null
          submitted_at: string | null
          terms_accepted_at: string | null
          user_id: string
        }
        ComputedFields: never
        Insert: {
          camera_accepted_at?: string | null
          created_at?: string
          id?: string
          name: string
          parents_accepted_at?: string | null
          submitted_at?: string | null
          terms_accepted_at?: string | null
          user_id: string
        }
        Update: {
          camera_accepted_at?: string | null
          created_at?: string
          id?: string
          name?: string
          parents_accepted_at?: string | null
          submitted_at?: string | null
          terms_accepted_at?: string | null
          user_id?: string
        }
        Relationships: []
      }
      user_roles: {
        Row: {
          role: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          role: string
          user_id: string
        }
        Update: {
          role?: string
          user_id?: string
        }
        Relationships: []
      }
      winners: {
        Row: {
          award: string
          created_at: string
          id: string
          sort_order: number
          team_id: string
          team_name: string
        }
        ComputedFields: never
        Insert: {
          award: string
          created_at?: string
          id?: string
          sort_order: number
          team_id: string
          team_name: string
        }
        Update: {
          award?: string
          created_at?: string
          id?: string
          sort_order?: number
          team_id?: string
          team_name?: string
        }
        Relationships: [
          {
            foreignKeyName: "winners_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: true
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      can_submit_round2: { Args: { p_team_id: string }; Returns: boolean }
      can_submit_slip: { Args: { p_team_id: string }; Returns: boolean }
      is_admin: { Args: Record<PropertyKey, never>; Returns: boolean }
      is_staff: { Args: Record<PropertyKey, never>; Returns: boolean }
      my_room: { Args: Record<PropertyKey, never>; Returns: number }
      review_payment: {
        Args: {
          p_decision: string
          p_payment_id: string
          p_reason?: string
          p_reference_no?: string
        }
        Returns: undefined
      }
      submit_registration: {
        Args: Record<PropertyKey, never>
        Returns: undefined
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  graphql_public: {
    Enums: {},
  },
  public: {
    Enums: {},
  },
} as const
