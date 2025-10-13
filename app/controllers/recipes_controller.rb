class RecipesController < ApplicationController
  # Solo ver es público; crear/editar/borrar requiere login
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_recipe, only: [:show, :edit, :update, :destroy]
  before_action :authorize_owner!, only: [:edit, :update, :destroy]

  # GET /recipes
  def index
    # Opcional: ?mine=1 muestra solo las mías si estoy logueado
    @recipes = params[:mine].present? && user_signed_in? ? current_user.recipes : Recipe.all
  end

  # GET /recipes/1
  def show
  end

  # GET /recipes/new
  def new
    @recipe = Recipe.new
  end

  # GET /recipes/1/edit
  def edit
  end

  # POST /recipes
  def create
    # 👇 clave: la receta nace del usuario logueado (no desde params)
    @recipe = current_user.recipes.build(recipe_params)

    respond_to do |format|
      if @recipe.save
        format.html { redirect_to @recipe, notice: "Recipe was successfully created." }
        format.json { render :show, status: :created, location: @recipe }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @recipe.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /recipes/1
  def update
    respond_to do |format|
      if @recipe.update(recipe_params)
        format.html { redirect_to @recipe, notice: "Recipe was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @recipe }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @recipe.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /recipes/1
  def destroy
    @recipe.destroy!
    respond_to do |format|
      format.html { redirect_to recipes_path, notice: "Recipe was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def set_recipe
    # Fix del bug: expect -> []
    @recipe = Recipe.find(params[:id])
  end

  # Solo dueño puede editar/actualizar/borrar
  def authorize_owner!
    redirect_to @recipe, alert: "No tienes permiso." unless @recipe.user == current_user
  end

  # ¡Importante! No permitir :user_id aquí
  def recipe_params
    params.require(:recipe).permit(:title, :cook_time, :difficulty, :instructions, :image)
  end
end
